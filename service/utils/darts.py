import numpy as np
import math

# Dartboard radius ratios (approximate standard values)
double_outer = 1.0
double_inner = 1.0 - 0.8 / 17.0
treble_outer = 10.7 / 17.0
treble_inner = 10.7 / 17.0 - 0.8 / 17.0
single_bull = 31.8 / 340.0
double_bull = 12.7 / 340.0
M_PI = math.pi  # Standard math constant
M_PI_2 = M_PI / 2.0

order = list(
    ([1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5, 20, 1])
)
order2 = list(([1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5, 20]))
corner_positions = {}
angle = 9
for i in range(20):
    angle += 18

    # Line end points (normalized coordinates for the line ending at the outer edge)
    # Note: sin/cos are swapped compared to standard dartboard angle calc
    # to match the original C++ code's coordinate system/orientation.
    outer_x = math.sin(angle)
    outer_y = math.cos(angle)
    point = np.array([np.sin(np.deg2rad(angle)), np.cos(np.deg2rad(angle)), 0.0])
    corner_positions[f"outside{order[i]}to{order[i+1]}"] = point
    corner_positions[f"outside{order[i+1]}to{order[i]}"] = point
print(corner_positions)


def coords_to_score(p: np.ndarray) -> tuple:
    """Placeholder for the scoring logic."""

    dist = np.linalg.norm(p)
    p20 = corner_positions["outside20to1"]
    angle = -(np.arctan2(p[1], p[0]) - np.arctan2(p20[1], p20[0]))
    if angle < 0:
        angle += 2 * M_PI
    i = (angle) / (M_PI / 10.0)
    section = order2[(int(i) + 0) % 20]
    mult = 0
    if dist > double_outer:
        mult = 0
        section = 0
    elif dist > double_inner:
        mult = 2
    elif dist > treble_outer:
        mult = 1
    elif dist > treble_inner:
        mult = 3
    elif dist > single_bull:
        mult = 1
    elif dist > double_bull:
        mult = 1
        section = 25
    else:
        mult = 2
        section = 25
    return mult, section


try:
    from .. import service_pb2
except ImportError:
    try:
        import service_pb2
    except ImportError:
        service_pb2 = None

import cv2


def get_board_wire_model_3d() -> tuple[np.ndarray, np.ndarray]:
    """Returns 3D (center_point, 20_outer_points) representing dartboard radial wires."""
    center = np.array([0.0, 0.0, 0.0], dtype=np.float32)
    outer_points = []
    angle = 9
    for _ in range(20):
        angle += 18
        pt = np.array(
            [np.sin(np.deg2rad(angle)), -np.cos(np.deg2rad(angle)), 0.0],
            dtype=np.float32,
        )
        outer_points.append(pt)
    return center, np.array(outer_points, dtype=np.float32)


def get_board_boundary_model_3d(
    radius_factor: float = 1.5, z: float = 0.02
) -> np.ndarray:
    """Returns 3D points representing the outer boundary polygon for ROI masking."""
    points = [np.array([0.0, 0.0, 0.0], dtype=np.float32)]
    angle = 9
    for _ in range(20):
        angle += 18
        pt = np.array(
            [
                radius_factor * np.sin(np.deg2rad(angle)),
                -radius_factor * np.cos(np.deg2rad(angle)),
                z,
            ],
            dtype=np.float32,
        )
        points.append(pt)
    return np.array(points, dtype=np.float32)


def project_board_wires(
    camera_matrix: np.ndarray,
    dist_coeffs: np.ndarray,
    rvec: np.ndarray,
    tvec: np.ndarray,
) -> list:
    """Projects 3D board radial wires into 2D camera image coordinates as Line protos."""
    if (
        camera_matrix is None
        or dist_coeffs is None
        or rvec is None
        or tvec is None
    ):
        return []

    center, outer_points = get_board_wire_model_3d()
    all_3d = np.vstack(([center], outer_points))
    img_points, _ = cv2.projectPoints(
        all_3d, rvec, tvec, camera_matrix, dist_coeffs
    )

    lines = []
    center_pt = img_points[0].ravel()
    for j in range(20):
        outer_pt = img_points[1 + j].ravel()
        if service_pb2 is not None:
            lines.append(
                service_pb2.Line(
                    a=service_pb2.Coordinate(
                        x=float(center_pt[0]), y=float(center_pt[1])
                    ),
                    b=service_pb2.Coordinate(
                        x=float(outer_pt[0]), y=float(outer_pt[1])
                    ),
                )
            )
    return lines


def compute_board_roi_mask(
    camera_matrix: np.ndarray | None = None,
    dist_coeffs: np.ndarray | None = None,
    rvec: np.ndarray | None = None,
    tvec: np.ndarray | None = None,
    width: int = 640,
    height: int = 480,
    buffer_px: int = 0,
    radius_factor: float = 1.5,
    z: float = 0.02,
    corners: list | None = None,
) -> np.ndarray | None:
    """Computes a 2D binary ROI mask polygon from projected board boundary points or explicit corners."""
    try:
        inpt = None
        if (
            camera_matrix is not None
            and dist_coeffs is not None
            and rvec is not None
            and tvec is not None
        ):
            boundary_3d = get_board_boundary_model_3d(radius_factor=radius_factor, z=z)
            img_points, _ = cv2.projectPoints(
                boundary_3d, rvec, tvec, camera_matrix, dist_coeffs
            )
            inpt = np.array(
                [
                    np.array(
                        [float(i.ravel()[0]), float(i.ravel()[1])], dtype=np.int32
                    )
                    for i in img_points
                ]
            )
        elif corners is not None and len(corners) >= 3:
            inpt = np.array(
                [
                    np.array([int(c.image_coord.x), int(c.image_coord.y)], dtype=np.int32)
                    for c in corners
                ]
            )

        if inpt is None or len(inpt) < 3:
            return None

        hull = cv2.convexHull(inpt)
        mask = np.zeros((height, width), dtype=np.uint8)
        cv2.fillPoly(mask, [hull], 255)

        if buffer_px > 0:
            ksize = 2 * buffer_px + 1
            kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (ksize, ksize))
            mask = cv2.dilate(mask, kernel, iterations=1)

        return mask
    except Exception:
        return None

