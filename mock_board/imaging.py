"""Synthetic JPEG renderer for Mock Board camera frames and hit-zoom crops."""

from io import BytesIO
import math
from typing import Any, Mapping, Sequence, Tuple

from PIL import Image, ImageDraw, ImageFont

from mock_board.scoring import (
    DOUBLE_BULL,
    DOUBLE_INNER,
    DOUBLE_OUTER,
    SECTOR_ORDER,
    SINGLE_BULL,
    TREBLE_INNER,
    TREBLE_OUTER,
)

CAMERA_LABELS: dict[str, str] = {
    "0": "CAM 0 · Top-Right",
    "1": "CAM 1 · Bottom-Right",
    "2": "CAM 2 · Bottom-Left",
    "3": "CAM 3 · Top-Left",
}

# Subtle per-camera view offset (dx, dy) in pixels so each feed looks distinct
_CAMERA_OFFSETS: dict[str, Tuple[int, int]] = {
    "0": (14, -10),
    "1": (14, 10),
    "2": (-14, 10),
    "3": (-14, -10),
}

_BG_COLOR = (18, 22, 28)
_SURROUND_COLOR = (26, 30, 38)
_BLACK_SLICE = (28, 31, 36)
_CREAM_SLICE = (238, 226, 200)
_RED_RING = (212, 54, 42)
_GREEN_RING = (34, 138, 76)
_WIRE_COLOR = (185, 192, 204)
_DART_COLOR = (255, 214, 10)
_DART_OUTLINE = (20, 20, 20)


def _board_to_px(
    x: float, y: float, cx: float, cy: float, radius: float
) -> Tuple[float, float]:
    """Convert normalized board coordinates (+Y up) to image pixel coordinates."""
    return (cx + x * radius, cy - y * radius)


def _sector_polygon(
    cx: float,
    cy: float,
    r_inner: float,
    r_outer: float,
    deg_start: float,
    deg_end: float,
    steps: int = 8,
) -> list[Tuple[float, float]]:
    """Build a polygon approximating an annular sector in screen coordinates.

    Angles are measured clockwise from +Y (12 o'clock = 0 deg).
    """
    pts: list[Tuple[float, float]] = []
    for i in range(steps + 1):
        deg = deg_start + (deg_end - deg_start) * (i / steps)
        rad = math.radians(deg)
        pts.append((cx + r_outer * math.sin(rad), cy - r_outer * math.cos(rad)))
    for i in range(steps, -1, -1):
        deg = deg_start + (deg_end - deg_start) * (i / steps)
        rad = math.radians(deg)
        pts.append((cx + r_inner * math.sin(rad), cy - r_inner * math.cos(rad)))
    return pts


def _draw_dartboard(
    draw: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    radius: float,
    plotted_throws: Sequence[Mapping[str, Any]],
    draw_numbers: bool = True,
) -> None:
    """Draw a 2D dartboard and plotted dart markers onto a PIL ImageDraw."""
    surround_r = radius * 1.16
    draw.ellipse(
        (cx - surround_r, cy - surround_r, cx + surround_r, cy + surround_r),
        fill=_SURROUND_COLOR,
        outline=(60, 68, 82),
        width=2,
    )

    r_double_out = radius * DOUBLE_OUTER
    r_double_in = radius * DOUBLE_INNER
    r_treble_out = radius * TREBLE_OUTER
    r_treble_in = radius * TREBLE_INNER
    r_single_bull = radius * SINGLE_BULL
    r_double_bull = radius * DOUBLE_BULL

    # SECTOR_ORDER[0] is 1 (9 deg to 27 deg clockwise from +Y).
    for idx, section in enumerate(SECTOR_ORDER):
        deg_start = 9.0 + idx * 18.0
        deg_end = deg_start + 18.0
        # 20 (idx 19) is dark + red rings; alternating around the board
        is_dark = (idx % 2) == 1
        main_color = _BLACK_SLICE if is_dark else _CREAM_SLICE
        ring_color = _RED_RING if is_dark else _GREEN_RING

        # Inner single (bull -> treble inner)
        draw.polygon(
            _sector_polygon(cx, cy, r_single_bull, r_treble_in, deg_start, deg_end),
            fill=main_color,
        )
        # Treble ring
        draw.polygon(
            _sector_polygon(cx, cy, r_treble_in, r_treble_out, deg_start, deg_end),
            fill=ring_color,
        )
        # Outer single (treble outer -> double inner)
        draw.polygon(
            _sector_polygon(cx, cy, r_treble_out, r_double_in, deg_start, deg_end),
            fill=main_color,
        )
        # Double ring
        draw.polygon(
            _sector_polygon(cx, cy, r_double_in, r_double_out, deg_start, deg_end),
            fill=ring_color,
        )

    # Bulls
    draw.ellipse(
        (cx - r_single_bull, cy - r_single_bull, cx + r_single_bull, cy + r_single_bull),
        fill=_GREEN_RING,
        outline=_WIRE_COLOR,
        width=1,
    )
    draw.ellipse(
        (cx - r_double_bull, cy - r_double_bull, cx + r_double_bull, cy + r_double_bull),
        fill=_RED_RING,
        outline=_WIRE_COLOR,
        width=1,
    )

    # Ring wires
    for r_wire in (r_double_out, r_double_in, r_treble_out, r_treble_in):
        draw.ellipse(
            (cx - r_wire, cy - r_wire, cx + r_wire, cy + r_wire),
            outline=_WIRE_COLOR,
            width=1,
        )

    # Radial wires & numbers
    font = ImageFont.load_default()
    for idx, section in enumerate(SECTOR_ORDER):
        rad = math.radians(9.0 + idx * 18.0)
        x1, y1 = cx + r_single_bull * math.sin(rad), cy - r_single_bull * math.cos(rad)
        x2, y2 = cx + r_double_out * math.sin(rad), cy - r_double_out * math.cos(rad)
        draw.line((x1, y1, x2, y2), fill=_WIRE_COLOR, width=1)

        if draw_numbers:
            mid_rad = math.radians(18.0 + idx * 18.0)
            nr = radius * 1.09
            nx, ny = cx + nr * math.sin(mid_rad), cy - nr * math.cos(mid_rad)
            draw.text((nx, ny), str(section), fill=(220, 226, 235), font=font, anchor="mm")

    # Plotted dart markers
    for throw in plotted_throws:
        px, py = _board_to_px(float(throw["x"]), float(throw["y"]), cx, cy, radius)
        r_dot = max(4.0, radius * 0.028)
        draw.ellipse(
            (px - r_dot, py - r_dot, px + r_dot, py + r_dot),
            fill=_DART_COLOR,
            outline=_DART_OUTLINE,
            width=2,
        )
        label = str(throw.get("label", ""))
        if label:
            draw.text(
                (px + r_dot + 3, py - r_dot - 2),
                label,
                fill=_DART_COLOR,
                font=font,
            )


def _encode_jpeg(img: Image.Image, quality: int = 85) -> bytes:
    buf = BytesIO()
    img.save(buf, format="JPEG", quality=quality)
    return buf.getvalue()


def render_camera_image(
    cam_id: str,
    plotted_throws: Sequence[Mapping[str, Any]] = (),
    width: int = 640,
    height: int = 480,
) -> bytes:
    """Render a synthetic JPEG camera frame for the given mock camera ID."""
    img = Image.new("RGB", (width, height), _BG_COLOR)
    draw = ImageDraw.Draw(img)

    dx, dy = _CAMERA_OFFSETS.get(cam_id, (0, 0))
    cx = width / 2.0 + dx
    cy = height / 2.0 + dy
    radius = min(width, height) * 0.37

    _draw_dartboard(draw, cx, cy, radius, plotted_throws, draw_numbers=True)

    # Top-left HUD badge
    font = ImageFont.load_default()
    badge_text = CAMERA_LABELS.get(cam_id, f"CAM {cam_id}")
    draw.rectangle((10, 10, 180, 32), fill=(15, 23, 36), outline=(56, 189, 248), width=1)
    draw.text((18, 21), badge_text, fill=(226, 232, 240), font=font, anchor="lm")

    return _encode_jpeg(img)


def render_hit_zoom_jpeg(
    x: float,
    y: float,
    label: str,
    plotted_throws: Sequence[Mapping[str, Any]] = (),
    size: int = 256,
) -> bytes:
    """Render a zoomed-in JPEG centered on the dart impact coordinates (x, y)."""
    img = Image.new("RGB", (size, size), _BG_COLOR)
    draw = ImageDraw.Draw(img)

    # Magnify board so the hit point sits at the center of the crop
    radius = size * 1.5
    cx = size / 2.0 - x * radius
    cy = size / 2.0 + y * radius

    _draw_dartboard(draw, cx, cy, radius, plotted_throws, draw_numbers=False)

    # Center crosshair reticle on the newly thrown dart
    mid = size / 2.0
    draw.ellipse((mid - 14, mid - 14, mid + 14, mid + 14), outline=(56, 189, 248), width=2)
    draw.line((mid - 20, mid, mid - 8, mid), fill=(56, 189, 248), width=2)
    draw.line((mid + 8, mid, mid + 20, mid), fill=(56, 189, 248), width=2)
    draw.line((mid, mid - 20, mid, mid - 8), fill=(56, 189, 248), width=2)
    draw.line((mid, mid + 8, mid, mid + 20), fill=(56, 189, 248), width=2)

    font = ImageFont.load_default()
    draw.rectangle((8, 8, 88, 28), fill=(15, 23, 36), outline=(255, 214, 10), width=1)
    draw.text((14, 18), f"HIT: {label}", fill=(255, 214, 10), font=font, anchor="lm")

    return _encode_jpeg(img)
