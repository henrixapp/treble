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


# print(coords_to_score(np.array([0, -0.5])))
# print(coords_to_score(np.array([0, 0.5])))
# print(coords_to_score(np.array([-0.5, 0])))
# print(coords_to_score(np.array([0.5, 0])))
# print(coords_to_score(corner_positions["outside5to12"]))
# print(np.arctan2(0, 5))
# print(np.arctan2(5, 0))


# print(slope(np.array([0, -5])))
# print(slope(np.array([5, -5])))
# print(slope(np.array([5, 0])))
# print(slope(np.array([-5, 0])))
