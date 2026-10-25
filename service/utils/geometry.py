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


def compute_3d_line(lines):
    """
    Triangulates 3D line from per-camera 2D lines and projection matrices
    via normalized Euclidean plane intersection.
    Returns (point1, point2) spanning the 3D ray segment near the board.
    """
    normals = []
    distances = []
    for l, M in lines:
        plane = M.T @ l
        n = plane[:3]
        norm = np.linalg.norm(n)
        if norm < 1e-9:
            continue
        normals.append(n / norm)
        distances.append(plane[3] / norm)

    if len(normals) < 2:
        return np.array([0.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0])

    N = np.array(normals)
    d = np.array(distances)

    # 3D line direction: nullspace of plane normals
    _, _, Vh = np.linalg.svd(N)
    v = Vh[-1, :]
    norm_v = np.linalg.norm(v)
    if norm_v > 1e-9:
        v = v / norm_v
    if v[2] < 0:
        v = -v

    # Solve for board plane intersection point (z=0) in least-squares
    A_2d = N[:, :2]
    b_2d = -d
    try:
        sol, residuals, rank, s = np.linalg.lstsq(A_2d, b_2d, rcond=None)
        if rank >= 2 and np.all(np.isfinite(sol)):
            p_board = np.array([sol[0], sol[1], 0.0])
        else:
            raise ValueError("Ill-conditioned board intersection")
    except Exception:
        # Fallback: point closest to origin orthogonal to v
        M_full = np.vstack([N, v])
        b_full = np.append(-d, 0.0)
        p_board = np.linalg.lstsq(M_full, b_full, rcond=None)[0]

    point1 = p_board
    point2 = p_board + 0.5 * v
    return point1, point2


def compute_3d_line_robust(
    lines,
    max_reprojection_error_px=settings.TRIANGULATION_MAX_REPROJECTION_ERROR_PX,
    camera_indices=None,
) -> Tuple[Optional[np.ndarray], Optional[np.ndarray], List[int]]:
    if camera_indices is None:
        camera_indices = list(range(len(lines)))

    if len(lines) < 2:
        return None, None, []

    n_cams = len(lines)
    best_inliers: List[int] = []
    best_err_sum = float("inf")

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
        p1_cand, p2_cand = compute_3d_line(sub_lines)
        errors = [reprojection_error_2d(l, M, p1_cand, p2_cand) for l, M in lines]
        inliers = [i for i, err in enumerate(errors) if err <= max_reprojection_error_px]
        if len(inliers) > len(best_inliers) or (
            len(inliers) == len(best_inliers)
            and sum(errors[i] for i in inliers) < best_err_sum
        ):
            best_inliers = inliers
            best_err_sum = sum(errors[i] for i in inliers)

    if len(best_inliers) >= 2:
        refined_lines = [lines[i] for i in best_inliers]
        p1_final, p2_final = compute_3d_line(refined_lines)
        final_indices = [camera_indices[i] for i in best_inliers]
        return p1_final, p2_final, final_indices

    # Fallback to greedy backward elimination
    point1, point2 = compute_3d_line(lines)
    errors = [
        reprojection_error_2d(l_params, proj_mat, point1, point2)
        for l_params, proj_mat in lines
    ]
    max_err = max(errors) if errors else 0.0

    if max_err > max_reprojection_error_px and len(lines) > 2:
        worst_idx = int(np.argmax(errors))
        remaining_lines = [l for i, l in enumerate(lines) if i != worst_idx]
        remaining_indices = [
            idx for i, idx in enumerate(camera_indices) if i != worst_idx
        ]
        return compute_3d_line_robust(
            remaining_lines,
            max_reprojection_error_px=max_reprojection_error_px,
            camera_indices=remaining_indices,
        )

    return point1, point2, camera_indices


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

