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
OUTSIDE_CORNER_NAMES = [
    "outside1to20", "outside20to5", "outside5to12", "outside12to9", "outside9to14",
    "outside14to11", "outside11to8", "outside8to16", "outside16to7", "outside7to19",
    "outside19to3", "outside3to17", "outside17to2", "outside2to15", "outside15to10",
    "outside10to6", "outside6to13", "outside13to4", "outside4to18", "outside18to1",
]
TREBLE_CORNER_NAMES = [name.replace("outside", "treble") for name in OUTSIDE_CORNER_NAMES]
ALL_CORNER_NAMES = OUTSIDE_CORNER_NAMES + TREBLE_CORNER_NAMES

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

    treble_point = np.array(
        [
            treble_outer * np.sin(np.deg2rad(angle)),
            treble_outer * np.cos(np.deg2rad(angle)),
            0.0,
        ]
    )
    corner_positions[f"treble{order[i]}to{order[i+1]}"] = treble_point
    corner_positions[f"treble{order[i+1]}to{order[i]}"] = treble_point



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


def rotate_corner_labels(corners: list, steps: int = 1) -> list:
    """
    Shifts assigned outsideXtoY and trebleXtoY corner names in lockstep around
    the 20-sector ring without altering the underlying 2D pixel coordinates.
    Positive steps rotate labels clockwise (e.g. step=+1 shifts outside1to20 -> outside18to1).
    """
    if service_pb2 is None or not corners:
        return list(corners)

    coord_by_name = {c.name: (float(c.image_coord.x), float(c.image_coord.y)) for c in corners}
    rotated = []
    n = len(OUTSIDE_CORNER_NAMES)
    # Note: OUTSIDE_CORNER_NAMES is ordered counter-clockwise (outside1to20, outside20to5, ...).
    # Rotating labels clockwise by `steps` sectors means the new corner at index i
    # takes the coordinate that was previously at index (i + steps) % 20.
    for ring_names in (OUTSIDE_CORNER_NAMES, TREBLE_CORNER_NAMES):
        present_indices = [i for i, name in enumerate(ring_names) if name in coord_by_name]
        if not present_indices:
            continue
        for i in range(n):
            src_name = ring_names[(i + steps) % n]
            dst_name = ring_names[i]
            if src_name in coord_by_name:
                x, y = coord_by_name[src_name]
                rotated.append(
                    service_pb2.Corner(
                        name=dst_name,
                        image_coord=service_pb2.Coordinate(x=x, y=y),
                    )
                )
    return rotated


def solve_constrained_planar_calibration(
    corners: list,
    width: int = 640,
    height: int = 480,
    existing_matrix: np.ndarray | None = None,
    existing_dist: np.ndarray | None = None,
) -> tuple[bool, np.ndarray | None, np.ndarray | None, np.ndarray | None, np.ndarray | None]:
    """
    Solves for (camera_matrix, dist_coeffs, rvec, tvec) from coplanar dartboard Calibration Corners.
    When > 10 corners are provided, runs Constrained Planar Calibration (fixing principal point,
    aspect ratio, tangential distortion, and higher-order radial terms k2/k3) and validates physical
    bounds before falling back to cv2.solvePnP.
    """
    valid_corners = [
        c
        for c in corners
        if c.name in corner_positions
        and (c.image_coord.x != 0 or c.image_coord.y != 0)
    ]
    if len(valid_corners) < 6:
        return False, None, None, None, None

    object_points = np.array(
        [corner_positions[c.name] for c in valid_corners], dtype=np.float32
    )
    image_points = np.array(
        [[c.image_coord.x, c.image_coord.y] for c in valid_corners],
        dtype=np.float32,
    )

    f_default = float(max(width, height))
    cx_default = float(width) / 2.0
    cy_default = float(height) / 2.0

    if len(valid_corners) > 10:
        f_seed = f_default
        if existing_matrix is not None and existing_matrix.shape == (3, 3):
            f_cand = float(existing_matrix[0, 0])
            if 0.25 * f_default <= f_cand <= 3.5 * f_default:
                f_seed = f_cand

        k_init = np.array(
            [[f_seed, 0.0, cx_default], [0.0, f_seed, cy_default], [0.0, 0.0, 1.0]],
            dtype=np.float32,
        )
        dist_init = np.zeros((5, 1), dtype=np.float32)
        flags = (
            cv2.CALIB_USE_INTRINSIC_GUESS
            | cv2.CALIB_FIX_PRINCIPAL_POINT
            | cv2.CALIB_FIX_ASPECT_RATIO
            | cv2.CALIB_ZERO_TANGENT_DIST
            | cv2.CALIB_FIX_K2
            | cv2.CALIB_FIX_K3
        )
        try:
            ret, mtx, dist_c, rvecs, tvecs = cv2.calibrateCamera(
                [object_points],
                [image_points],
                (int(width), int(height)),
                k_init,
                dist_init,
                flags=flags,
            )
            if (
                ret
                and len(rvecs) > 0
                and len(tvecs) > 0
                and np.isfinite(ret)
                and ret < 25.0
                and (0.25 * f_default <= float(mtx[0, 0]) <= 3.5 * f_default)
                and abs(float(dist_c.ravel()[0])) <= 0.65
            ):
                return True, mtx, dist_c, rvecs[0], tvecs[0]
        except Exception:
            pass

    matrix = existing_matrix
    dist = existing_dist
    if matrix is None:
        matrix = np.array(
            [[f_default, 0.0, cx_default], [0.0, f_default, cy_default], [0.0, 0.0, 1.0]],
            dtype=np.float32,
        )
    if dist is None:
        dist = np.zeros(5, dtype=np.float32)

    try:
        success, rvec, tvec = cv2.solvePnP(
            object_points,
            image_points,
            matrix,
            dist,
            flags=cv2.SOLVEPNP_ITERATIVE,
        )
        if success:
            return True, matrix, dist, rvec, tvec
    except Exception:
        pass

    return False, None, None, None, None



