"""Pure-Python dartboard geometry and scoring matching service/utils/darts.py."""

import math
from typing import Tuple

DOUBLE_OUTER = 1.0
DOUBLE_INNER = 1.0 - 0.8 / 17.0
TREBLE_OUTER = 10.7 / 17.0
TREBLE_INNER = 10.7 / 17.0 - 0.8 / 17.0
SINGLE_BULL = 31.8 / 340.0
DOUBLE_BULL = 12.7 / 340.0

SECTOR_ORDER = [
    1, 18, 4, 13, 6, 10, 15, 2, 17, 3,
    19, 7, 16, 8, 11, 14, 9, 12, 5, 20,
]

# Boundary vector between 20 and 1 (at +9 degrees clockwise from +Y axis)
_P20_X = math.sin(math.radians(9.0 + 18.0 * 19.0 + 18.0))
_P20_Y = math.cos(math.radians(9.0 + 18.0 * 19.0 + 18.0))
# Note: in service/utils/darts.py, corner_positions["outside20to1"] is at angle = 9 + 18*20 = 369 deg = 9 deg
_REF_X = math.sin(math.radians(9.0))
_REF_Y = math.cos(math.radians(9.0))


def coords_to_score(x: float, y: float) -> Tuple[int, int]:
    """Map normalized board coordinates (double_outer=1.0) to (multiplicity, section)."""
    dist = math.hypot(x, y)
    if dist > DOUBLE_OUTER:
        return (0, 0)
    if dist <= DOUBLE_BULL:
        return (2, 25)
    if dist <= SINGLE_BULL:
        return (1, 25)

    angle = -(math.atan2(y, x) - math.atan2(_REF_Y, _REF_X))
    if angle < 0:
        angle += 2.0 * math.pi
    idx = int(angle / (math.pi / 10.0)) % 20
    section = SECTOR_ORDER[idx]

    if dist > DOUBLE_INNER:
        return (2, section)
    if dist > TREBLE_OUTER:
        return (1, section)
    if dist > TREBLE_INNER:
        return (3, section)
    return (1, section)


def format_score_label(multiplicity: int, section: int) -> str:
    """Format a (multiplicity, section) pair into a human-readable dart label."""
    if multiplicity == 0 or section == 0:
        return "MISS"
    if section == 25:
        return "50" if multiplicity == 2 else "25"
    prefix = {1: "", 2: "D", 3: "T"}.get(multiplicity, "")
    return f"{prefix}{section}"
