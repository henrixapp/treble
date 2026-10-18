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


def project_board_point(
    point_3d: np.ndarray,
    camera_matrix: np.ndarray | None,
    dist_coeffs: np.ndarray | None,
    rvec: np.ndarray | None,
    tvec: np.ndarray | None,
) -> np.ndarray | None:
    """Projects a 3D board point (e.g. [x, y, 0.0]) into 2D camera image coordinates using cv2.projectPoints."""
    if (
        point_3d is None
        or camera_matrix is None
        or rvec is None
        or tvec is None
    ):
        return None
    pt = np.asarray(point_3d, dtype=np.float32).ravel()
    if pt.size < 2:
        return None
    z = float(pt[2]) if pt.size >= 3 else 0.0
    pts_3d = np.array([[float(pt[0]), float(pt[1]), z]], dtype=np.float32)
    dist = (
        np.asarray(dist_coeffs, dtype=np.float32)
        if dist_coeffs is not None
        else np.zeros(5, dtype=np.float32)
    )
    img_points, _ = cv2.projectPoints(
        pts_3d,
        np.asarray(rvec, dtype=np.float32),
        np.asarray(tvec, dtype=np.float32),
        np.asarray(camera_matrix, dtype=np.float32),
        dist,
    )
    return img_points.ravel()[:2]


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


CORNER_PAIRS = [
    ("outside1to20", "outside19to3"),
    ("outside20to5", "outside3to17"),
    ("outside5to12", "outside17to2"),
    ("outside12to9", "outside2to15"),
    ("outside9to14", "outside15to10"),
    ("outside14to11", "outside10to6"),
    ("outside11to8", "outside6to13"),
    ("outside8to16", "outside13to4"),
    ("outside16to7", "outside4to18"),
    ("outside7to19", "outside18to1"),
]


def get_circle_points_3d(radius: float, num_points: int = 64) -> np.ndarray:
    """Returns 3D coordinates of a circle on the dartboard plane matching corner_positions orientation."""
    angles = np.linspace(0, 2 * np.pi, num=num_points, endpoint=False)
    return np.array(
        [[radius * np.sin(a), radius * np.cos(a), 0.0] for a in angles],
        dtype=np.float32,
    )


def project_calibration_wireframe(
    camera_matrix: np.ndarray,
    dist_coeffs: np.ndarray,
    rvec: np.ndarray,
    tvec: np.ndarray,
    num_ring_points: int = 64,
):
    """Projects 3D board wires (10 opposite radial lines, outer double ring, treble outer and inner rings)."""
    if service_pb2 is None:
        return None

    if (
        camera_matrix is None
        or dist_coeffs is None
        or rvec is None
        or tvec is None
    ):
        return service_pb2.CalibrationWireframe(
            valid=False, error_message="Camera parameters not available"
        )

    # 1. 10 Opposite radial lines (20 endpoints)
    radial_pts_3d = []
    for name_a, name_b in CORNER_PAIRS:
        radial_pts_3d.append(corner_positions[name_a])
        radial_pts_3d.append(corner_positions[name_b])
    radial_pts_3d = np.array(radial_pts_3d, dtype=np.float32)

    # 2. Rings (outer, treble_outer, treble_inner)
    outer_ring_3d = get_circle_points_3d(double_outer, num_points=num_ring_points)
    treble_out_3d = get_circle_points_3d(treble_outer, num_points=num_ring_points)
    treble_in_3d = get_circle_points_3d(treble_inner, num_points=num_ring_points)

    all_3d = np.vstack([radial_pts_3d, outer_ring_3d, treble_out_3d, treble_in_3d])
    img_points, _ = cv2.projectPoints(all_3d, rvec, tvec, camera_matrix, dist_coeffs)
    pts_2d = img_points.reshape(-1, 2)

    radial_lines = []
    idx = 0
    for _ in range(len(CORNER_PAIRS)):
        p1 = pts_2d[idx]
        p2 = pts_2d[idx + 1]
        radial_lines.append(
            service_pb2.Line(
                a=service_pb2.Coordinate(x=float(p1[0]), y=float(p1[1])),
                b=service_pb2.Coordinate(x=float(p2[0]), y=float(p2[1])),
            )
        )
        idx += 2

    def to_coords(slice_pts):
        return [
            service_pb2.Coordinate(x=float(pt[0]), y=float(pt[1]))
            for pt in slice_pts
        ]

    outer_coords = to_coords(pts_2d[idx : idx + num_ring_points])
    idx += num_ring_points

    treble_out_coords = to_coords(pts_2d[idx : idx + num_ring_points])
    idx += num_ring_points

    treble_in_coords = to_coords(pts_2d[idx : idx + num_ring_points])

    return service_pb2.CalibrationWireframe(
        valid=True,
        radial_lines=radial_lines,
        outer_ring=outer_coords,
        treble_outer_ring=treble_out_coords,
        treble_inner_ring=treble_in_coords,
    )


