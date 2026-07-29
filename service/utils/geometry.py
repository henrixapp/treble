import numpy as np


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


def compute_3d_line(lines):

    A = np.vstack([M.T @ l for l, M in lines])
    # 3. Use SVD to find the null space (the 3D line)
    # The last two rows of Vh (or last two columns of V) span the 3D line
    _, _, Vh = np.linalg.svd(A)

    # Two points in homogeneous coordinates that define the 3D line
    X1 = Vh[2, :]
    X2 = Vh[3, :]

    # Convert from homogeneous to Euclidean coordinates (x, y, z)
    point1 = X1[:3] / X1[3]
    point2 = X2[:3] / X2[3]

    return point1, point2


def slopeInDegreeFromLine(vec):
    slope = np.arctan2(vec[1], vec[0]) - np.arctan2(1, 0)

    grad = np.abs(int(np.rad2deg(slope) + 360) % 180)

    return grad


print(np.where(np.array([[1, 2]]) > 3))
print(sum(np.array([[1, 2]]) > 3))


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
