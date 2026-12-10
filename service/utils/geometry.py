import itertools
import numpy as np
try:
    import service.settings as settings
except ImportError:
    import settings
from typing import Tuple, Optional, List


def points_to_line(points):
    """
    p1, p2: (x, y) coordinates
    Returns: [a, b, c] such that ax + by + c = 0
    """
    # Convert to homogeneous coordinates [x, y, 1]
    pt1 = np.array([points[0][0], points[0][1], 1])
    pt2 = np.array([points[1][0], points[1][1], 1])

    # The line is the cross product of the two points
    line = np.cross(pt1, pt2)

    # Normalize (optional, but good for stability)
    return line / np.linalg.norm(line[:2])


def undistort_line_points(points, camera_matrix, dist_coeffs):
    """
    Undistorts 2D image points into linear pinhole camera coordinates matching P = K @ [R | t].
    """
    if (
        camera_matrix is None
        or dist_coeffs is None
        or not np.any(np.abs(dist_coeffs) > 1e-6)
    ):
        return np.asarray(points, dtype=np.float32)

    import cv2
    pts = np.asarray(points, dtype=np.float32).reshape(-1, 1, 2)
    undist = cv2.undistortPoints(pts, camera_matrix, dist_coeffs, P=camera_matrix)
    return undist.reshape(-1, 2)


def reprojection_error_2d(line_params, proj_matrix, point1_3d, point2_3d) -> float:
    """
    Projects 3D points point1_3d and point2_3d into 2D homogeneous space via proj_matrix.
    Measures perpendicular distance of projected 2D line to the 2D line equation line_params = [a, b, c].
    """
    pt1_hom = np.append(point1_3d, 1.0)
    pt2_hom = np.append(point2_3d, 1.0)

    p1_proj = proj_matrix @ pt1_hom
    p2_proj = proj_matrix @ pt2_hom

    if abs(p1_proj[2]) < 1e-9 or abs(p2_proj[2]) < 1e-9:
        return float("inf")

    p1_2d = p1_proj[:2] / p1_proj[2]
    p2_2d = p2_proj[:2] / p2_proj[2]

    a, b, c = line_params[0], line_params[1], line_params[2]
    norm = np.linalg.norm([a, b])
    if norm < 1e-9:
        return 0.0

    d1 = abs(a * p1_2d[0] + b * p1_2d[1] + c) / norm
    d2 = abs(a * p2_2d[0] + b * p2_2d[1] + c) / norm

    return float((d1 + d2) / 2.0)


def project_point_2d(proj_matrix, point_3d) -> Optional[np.ndarray]:
    """Projects a 3D point into 2D undistorted image coordinates via proj_matrix."""
    pt_hom = np.append(np.asarray(point_3d, dtype=np.float64), 1.0)
    proj = proj_matrix @ pt_hom
    if abs(proj[2]) < 1e-9 or not np.all(np.isfinite(proj)):
        return None
    return (proj[:2] / proj[2]).astype(np.float64)


def tip_projection_error_2d(proj_matrix, point_3d, tail_2d, tip_2d) -> float:
    """
    Measures distance between the projected 3D board entry point and the detected 2D tip.
    Adds a directional penalty if the projected point falls behind the shaft midpoint (toward the tail).
    """
    proj_2d = project_point_2d(proj_matrix, point_3d)
    if proj_2d is None:
        return float("inf")

    tail = np.asarray(tail_2d, dtype=np.float64)
    tip = np.asarray(tip_2d, dtype=np.float64)
    dist = float(np.linalg.norm(proj_2d - tip))

    shaft_vec = tip - tail
    shaft_len = float(np.linalg.norm(shaft_vec))
    if shaft_len > 1e-6:
        u = shaft_vec / shaft_len
        along = float(np.dot(proj_2d - tail, u))
        if along < 0.5 * shaft_len:
            dist += 100.0 + (0.5 * shaft_len - along)

    return dist


def is_physically_plausible_dart(
    point1_3d: np.ndarray,
    point2_3d: np.ndarray,
    max_board_radius: float = settings.TRIANGULATION_MAX_BOARD_RADIUS,
    min_normal_cos: float = settings.TRIANGULATION_MIN_DART_NORMAL_COS,
) -> bool:
    """Checks that a triangulated 3D dart ray hits near the board and enters at a plausible angle."""
    if (
        point1_3d is None
        or point2_3d is None
        or not np.all(np.isfinite(point1_3d))
        or not np.all(np.isfinite(point2_3d))
    ):
        return False

    v = np.asarray(point2_3d, dtype=np.float64) - np.asarray(point1_3d, dtype=np.float64)
    v_norm = float(np.linalg.norm(v))
    if v_norm < 1e-9:
        return False
    v_unit = v / v_norm
    if abs(float(v_unit[2])) < min_normal_cos:
        return False

    hit = intersect_line_plane(point1_3d, v, [0, 0, 1, 0])
    if hit is None or isinstance(hit, str) or not np.all(np.isfinite(hit)):
        return False

    board_r = float(np.hypot(hit[0], hit[1]))
    return board_r <= max_board_radius


def estimate_sector_rotation_hint(
    line_params,
    camera_matrix: np.ndarray,
    rvec: np.ndarray,
    tvec: np.ndarray,
    point1_3d: np.ndarray,
    point2_3d: np.ndarray,
    max_aligned_error_px: float = 12.0,
) -> Optional[Tuple[int, float]]:
    """
    Tests discrete 18-degree board-plane rotations (k in 1..19) of a camera's extrinsics
    to check whether a large reprojection error is explained by rotated calibration labels.
    Returns (signed_sector_steps, best_error_px) or None if no rotation explains the error.
    """
    if (
        camera_matrix is None
        or rvec is None
        or tvec is None
        or point1_3d is None
        or point2_3d is None
    ):
        return None

    import cv2

    K = np.asarray(camera_matrix, dtype=np.float64).reshape(3, 3)
    R, _ = cv2.Rodrigues(np.asarray(rvec, dtype=np.float64).reshape(3, 1))
    t = np.asarray(tvec, dtype=np.float64).reshape(3, 1)
    P_orig = K @ np.hstack((R, t))
    orig_err = reprojection_error_2d(line_params, P_orig, point1_3d, point2_3d)

    best_k = None
    best_err = float("inf")
    for k in range(1, 20):
        theta = np.deg2rad(k * 18.0)
        c, s = np.cos(theta), np.sin(theta)
        Rz = np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float64)
        P_rot = K @ np.hstack((R @ Rz, t))
        err = reprojection_error_2d(line_params, P_rot, point1_3d, point2_3d)
        if err < best_err:
            best_err = err
            best_k = k

    if best_k is not None and best_err <= max_aligned_error_px and best_err < orig_err * 0.35:
        signed_k = best_k if best_k <= 10 else best_k - 20
        return signed_k, float(best_err)
    return None


def compute_3d_line(lines, weights=None):
    """
    Triangulates 3D line from per-camera 2D lines and projection matrices
    via normalized (optionally confidence-weighted) Euclidean plane intersection.
    Returns (point1, point2) spanning the 3D ray segment near the board.
    """
    normals = []
    distances = []
    row_weights = []
    for idx, (l, M) in enumerate(lines):
        plane = M.T @ l
        n = plane[:3]
        norm = np.linalg.norm(n)
        if norm < 1e-9:
            continue
        w = 1.0
        if weights is not None and idx < len(weights):
            w = max(0.05, float(weights[idx]))
        normals.append(n / norm)
        distances.append(plane[3] / norm)
        row_weights.append(np.sqrt(w))

    if len(normals) < 2:
        return np.array([0.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0])

    N = np.array(normals)
    d = np.array(distances)
    W = np.array(row_weights)

    N_w = N * W[:, None]
    d_w = d * W

    # 3D line direction: nullspace of weighted plane normals
    _, _, Vh = np.linalg.svd(N_w)
    v = Vh[-1, :]
    norm_v = np.linalg.norm(v)
    if norm_v > 1e-9:
        v = v / norm_v
    if v[2] < 0:
        v = -v

    # Solve for board plane intersection point (z=0) in weighted least-squares
    A_2d = N_w[:, :2]
    b_2d = -d_w
    try:
        sol, residuals, rank, s = np.linalg.lstsq(A_2d, b_2d, rcond=None)
        if rank >= 2 and np.all(np.isfinite(sol)):
            p_board = np.array([sol[0], sol[1], 0.0])
        else:
            raise ValueError("Ill-conditioned board intersection")
    except Exception:
        # Fallback: point closest to origin orthogonal to v
        M_full = np.vstack([N_w, v])
        b_full = np.append(-d_w, 0.0)
        p_board = np.linalg.lstsq(M_full, b_full, rcond=None)[0]

    point1 = p_board
    point2 = p_board + 0.5 * v
    return point1, point2


def compute_3d_line_robust(
    lines,
    max_reprojection_error_px=settings.TRIANGULATION_MAX_REPROJECTION_ERROR_PX,
    camera_indices=None,
    segments_2d=None,
    confidences=None,
    max_tip_error_px=settings.TRIANGULATION_MAX_TIP_ERROR_PX,
    strict_pair_max_tip_error_px=settings.TRIANGULATION_STRICT_PAIR_MAX_TIP_ERROR_PX,
) -> Tuple[Optional[np.ndarray], Optional[np.ndarray], List[int]]:
    if camera_indices is None:
        camera_indices = list(range(len(lines)))

    if len(lines) < 2:
        return None, None, []

    n_cams = len(lines)
    use_tips = segments_2d is not None and len(segments_2d) == n_cams
    cam_confs = (
        [max(0.05, float(c)) for c in confidences]
        if confidences is not None and len(confidences) == n_cams
        else [1.0] * n_cams
    )

    best_inliers: List[int] = []
    best_cost = float("inf")

    # Evaluate combinations of size >= 2 (all subsets for small camera counts, full + pairs for larger)
    subsets_to_try = []
    if n_cams <= 5:
        for r in range(2, n_cams + 1):
            for combo in itertools.combinations(range(n_cams), r):
                subsets_to_try.append(combo)
    else:
        subsets_to_try.append(tuple(range(n_cams)))
        for combo in itertools.combinations(range(n_cams), 2):
            subsets_to_try.append(combo)

    for combo in subsets_to_try:
        sub_lines = [lines[i] for i in combo]
        sub_weights = [cam_confs[i] for i in combo]
        p1_cand, p2_cand = compute_3d_line(sub_lines, weights=sub_weights)
        if not is_physically_plausible_dart(p1_cand, p2_cand):
            continue

        line_errors = [reprojection_error_2d(l, M, p1_cand, p2_cand) for l, M in lines]
        tip_errors = (
            [
                tip_projection_error_2d(
                    lines[i][1], p1_cand, segments_2d[i][0], segments_2d[i][1]
                )
                for i in range(n_cams)
            ]
            if use_tips
            else [0.0] * n_cams
        )

        inliers = [
            i
            for i in range(n_cams)
            if line_errors[i] <= max_reprojection_error_px
            and (not use_tips or tip_errors[i] <= max_tip_error_px)
        ]

        if len(inliers) < 2:
            continue

        # Strict tip-consistency gate for 2-camera solutions (since 2 planes always have ~0 line error)
        if len(inliers) == 2 and use_tips:
            if any(tip_errors[i] > strict_pair_max_tip_error_px for i in inliers):
                continue

        cost = sum(
            line_errors[i] + (0.5 * tip_errors[i] if use_tips else 0.0) - 5.0 * cam_confs[i]
            for i in inliers
        )
        if len(inliers) > len(best_inliers) or (
            len(inliers) == len(best_inliers) and cost < best_cost
        ):
            best_inliers = inliers
            best_cost = cost

    if len(best_inliers) >= 2:
        refined_lines = [lines[i] for i in best_inliers]
        refined_weights = [cam_confs[i] for i in best_inliers]
        p1_final, p2_final = compute_3d_line(refined_lines, weights=refined_weights)
        final_indices = [camera_indices[i] for i in best_inliers]
        return p1_final, p2_final, final_indices

    return None, None, []


def slopeInDegreeFromLine(vec):
    slope = np.arctan2(vec[1], vec[0]) - np.arctan2(1, 0)

    grad = np.abs(int(np.rad2deg(slope) + 360) % 180)

    return grad


def intersect_line_plane(p0, d, plane_params):
    """
    p0: Point on the line (numpy array [x, y, z])
    d: Direction vector of the line (numpy array [vx, vy, vz])
    plane_params: [A, B, C, D] where Ax + By + Cz + D = 0
    """
    n = np.array(plane_params[:3])
    D = plane_params[3]

    # Calculate the dot product of normal and direction
    dot_nd = np.dot(n, d)

    # Check if line is parallel to the plane
    if abs(dot_nd) < 1e-6:
        # Check if line lies on the plane
        if abs(np.dot(n, p0) + D) < 1e-6:
            return "The line lies within the plane (infinite intersections)."
        else:
            return None  # No intersection

    # Solve for t
    t = -(D + np.dot(n, p0)) / dot_nd

    # Calculate the intersection point
    intersection_point = p0 + t * d
    return intersection_point

