import math
import cv2
import numpy as np

try:
    from . import service_pb2
    from .utils import darts
except ImportError:
    try:
        import service_pb2
    except ImportError:
        service_pb2 = None
    from utils import darts


def _cw_angle_from_top(pt: np.ndarray, center: np.ndarray) -> float:
    ang = math.atan2(float(pt[0] - center[0]), -float(pt[1] - center[1]))
    return ang + 2.0 * math.pi if ang < 0.0 else ang


def _ellipse_normalized_dist(pt: np.ndarray, ell: tuple) -> float:
    (cx, cy), (ma, MA), angle_deg = ell
    a, b = ma / 2.0, MA / 2.0
    if a < 1e-3 or b < 1e-3:
        return 999.0
    th = np.deg2rad(angle_deg)
    dx, dy = float(pt[0] - cx), float(pt[1] - cy)
    rx = dx * math.cos(th) + dy * math.sin(th)
    ry = -dx * math.sin(th) + dy * math.cos(th)
    return math.sqrt((rx / a) ** 2 + (ry / b) ** 2)


def _sample_bilinear(channel: np.ndarray, x: np.ndarray, y: np.ndarray) -> np.ndarray:
    return cv2.remap(
        channel,
        np.asarray(x, dtype=np.float32),
        np.asarray(y, dtype=np.float32),
        cv2.INTER_LINEAR,
        borderMode=cv2.BORDER_REPLICATE,
    ).ravel()


def _project_3d(
    pts_3d: list | np.ndarray,
    rvec: np.ndarray,
    tvec: np.ndarray,
    mtx: np.ndarray,
    dist: np.ndarray,
) -> np.ndarray:
    p, _ = cv2.projectPoints(
        np.asarray(pts_3d, dtype=np.float32), rvec, tvec, mtx, dist
    )
    return p.reshape(-1, 2)


def _score_sector_20_orientation(
    treble_g: list,
    double_g: list,
    treble_r: list,
    double_r: list,
    bull_center: np.ndarray,
    lum: np.ndarray,
    rg_signed: np.ndarray,
    rg_abs: np.ndarray,
    w: int,
    h: int,
) -> int:
    """
    Evaluates the 10 discrete rotational alignments m in {0..9} (where green pair m is Sector 1,
    immediately clockwise from Sector 20) using outer surround logo whiteness (WINMAU at Sector 20,
    BLADE at opposite Sector 3), red '6' badge asymmetry near Sector 17, and a mild upright prior.
    Returns the optimal cyclic shift m in {0..9}.
    """
    r_treble_mid = 0.5 * (darts.treble_outer + darts.treble_inner)
    r_double_mid = 0.5 * (darts.double_outer + darts.double_inner)

    # First solve pose for m = 0 to sample the 20 sectors in canonical board space
    obj_pts = [[0.0, 0.0, 0.0]]
    img_pts = [bull_center]
    for k in range(10):
        s_red = 2 * k
        ang_red = np.deg2rad(s_red * 18.0)
        if treble_r[k] is not None:
            obj_pts.append(
                [r_treble_mid * np.sin(ang_red), r_treble_mid * np.cos(ang_red), 0.0]
            )
            img_pts.append(treble_r[k][2])
        if double_r[k] is not None:
            obj_pts.append(
                [r_double_mid * np.sin(ang_red), r_double_mid * np.cos(ang_red), 0.0]
            )
            img_pts.append(double_r[k][2])

        s_green = 2 * k + 1
        ang_green = np.deg2rad(s_green * 18.0)
        obj_pts.append(
            [r_treble_mid * np.sin(ang_green), r_treble_mid * np.cos(ang_green), 0.0]
        )
        img_pts.append(treble_g[k][2])
        obj_pts.append(
            [r_double_mid * np.sin(ang_green), r_double_mid * np.cos(ang_green), 0.0]
        )
        img_pts.append(double_g[k][2])

    obj_arr = np.array(obj_pts, dtype=np.float32)
    img_arr = np.array(img_pts, dtype=np.float32)

    f_init = float(max(w, h))
    k_init = np.array(
        [[f_init, 0.0, w / 2.0], [0.0, f_init, h / 2.0], [0.0, 0.0, 1.0]],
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
        ret, mtx, dist, rvecs, tvecs = cv2.calibrateCamera(
            [obj_arr], [img_arr], (w, h), k_init, dist_init, flags=flags
        )
        rvec, tvec = rvecs[0], tvecs[0]
    except Exception:
        ok, rvec, tvec = cv2.solvePnP(obj_arr, img_arr, k_init, dist_init)
        if not ok:
            return 0
        mtx, dist = k_init, dist_init

    white_surround = np.clip(lum - 110.0, 0.0, None) * np.clip(
        1.0 - rg_abs / 25.0, 0.0, 1.0
    )
    red_surround = np.clip(rg_signed - 12.0, 0.0, None)

    sector_white = np.zeros(20, dtype=np.float32)
    sector_red = np.zeros(20, dtype=np.float32)
    rs_logo = np.linspace(1.035, 1.125, 9)

    for s in range(20):
        ang_c = np.deg2rad(s * 18.0)
        angs = ang_c + np.deg2rad(np.linspace(-7.0, 7.0, 13))
        pts = [[r * math.sin(a), r * math.cos(a), 0.0] for r in rs_logo for a in angs]
        uv = _project_3d(pts, rvec, tvec, mtx, dist)
        sector_white[s] = float(
            np.mean(_sample_bilinear(white_surround, uv[:, 0], uv[:, 1]))
        )
        sector_red[s] = float(
            np.mean(_sample_bilinear(red_surround, uv[:, 0], uv[:, 1]))
        )

    best_m = 0
    best_score = -1e9
    for m in range(10):
        s20 = (2 * m) % 20
        s1 = (2 * m + 1) % 20
        s5 = (2 * m - 1) % 20
        s3 = (2 * m + 10) % 20
        s19 = (2 * m + 11) % 20
        s17 = (2 * m + 9) % 20

        top_logo = (
            1.2 * sector_white[s20]
            + 0.4 * sector_white[s1]
            + 0.4 * sector_white[s5]
        )
        bot_logo = (
            1.0 * sector_white[s3]
            + 0.5 * sector_white[s19]
            + 0.4 * sector_white[s17]
            + 0.8 * sector_red[s17]
        )
        # Upright tie-breaker: angle of red sector m from top of image
        ang_g_prev = _cw_angle_from_top(double_g[(m - 1) % 10][2], bull_center)
        ang_g_curr = _cw_angle_from_top(double_g[m][2], bull_center)
        mid_ang = (ang_g_prev + 0.5 * ((ang_g_curr - ang_g_prev) % (2.0 * math.pi))) % (
            2.0 * math.pi
        )
        upright_bonus = 12.0 * math.cos(mid_ang)

        total = top_logo + 0.85 * bot_logo + upright_bonus
        if total > best_score:
            best_score = total
            best_m = m

    return best_m


def auto_detect_corners(frame: np.ndarray) -> list:
    """
    Performs classical inside-out Corner Auto-Detection on a BGR camera frame:
    1. Segments green & red treble/double ring segments and the bullseye in CIE LAB + HSV.
    2. Pairs the 10 green treble and 10 green double segments by ray angle and matches the
       10 interleaved red treble and double segments.
    3. Scores the 10 candidate rotational alignments (Sector Orientation) using surround logos.
    4. Fits an initial Constrained Planar Calibration model, refines the 20 radial spoke angles
       and outer double (r=1.0) / outer treble (r=10.7/17.0) ring intersections to sub-pixel
       precision, and regularizes via a final Constrained Planar Calibration fit.
    Returns up to 40 `service_pb2.Corner` objects (20 `outsideXtoY` + 20 `trebleXtoY`).
    """
    if service_pb2 is None or frame is None or getattr(frame, "size", 0) == 0:
        return []

    h, w = frame.shape[:2]
    lab = cv2.cvtColor(frame, cv2.COLOR_BGR2LAB)
    hsv = cv2.cvtColor(frame, cv2.COLOR_BGR2HSV)
    L, A, _ = cv2.split(lab)
    _, S, V = cv2.split(hsv)

    rg_signed = A.astype(np.float32) - 128.0
    rg_abs = np.abs(rg_signed)
    lum = L.astype(np.float32)

    red_mask = ((A > 140) & (V > 38) & (S > 42)).astype(np.uint8) * 255
    green_mask = ((A < 117) & (V > 32) & (S > 32)).astype(np.uint8) * 255

    num_g, labels_g, stats_g, centroids_g = cv2.connectedComponentsWithStats(green_mask)
    valid_g = [
        (idx, int(stats_g[idx, cv2.CC_STAT_AREA]), centroids_g[idx])
        for idx in range(1, num_g)
        if stats_g[idx, cv2.CC_STAT_AREA] >= 12
    ]

    if len(valid_g) < 21:
        return _fallback_ellipse_corners(frame)

    g_pts = np.array([c for _, _, c in valid_g], dtype=np.float32)
    approx_center = np.median(g_pts, axis=0)
    bull_g_idx, _, bull_center = min(
        valid_g, key=lambda item: float(np.linalg.norm(item[2] - approx_center))
    )
    bull_center = bull_center.astype(np.float32)

    num_r, _, stats_r, centroids_r = cv2.connectedComponentsWithStats(red_mask)
    for idx in range(1, num_r):
        area = stats_r[idx, cv2.CC_STAT_AREA]
        if 4 <= area <= 600:
            c = centroids_r[idx].astype(np.float32)
            if np.linalg.norm(c - bull_center) < 25.0:
                bull_center = 0.5 * bull_center + 0.5 * c
                break

    other_g = [item for item in valid_g if item[0] != bull_g_idx]
    # Keep the 20 largest green ring components if tiny noise blobs exist
    if len(other_g) > 20:
        other_g.sort(key=lambda item: item[1], reverse=True)
        other_g = other_g[:20]

    other_g.sort(key=lambda item: _cw_angle_from_top(item[2], bull_center))
    ang0 = _cw_angle_from_top(other_g[0][2], bull_center)
    ang1 = _cw_angle_from_top(other_g[1][2], bull_center)
    ang_last = _cw_angle_from_top(other_g[-1][2], bull_center)
    if (ang0 - ang_last) % (2.0 * math.pi) < (ang1 - ang0) % (2.0 * math.pi):
        other_g = [other_g[-1]] + other_g[:-1]

    treble_g = []
    double_g = []
    for k in range(10):
        b1, b2 = other_g[2 * k], other_g[2 * k + 1]
        if np.linalg.norm(b1[2] - bull_center) < np.linalg.norm(b2[2] - bull_center):
            treble_g.append(b1)
            double_g.append(b2)
        else:
            treble_g.append(b2)
            double_g.append(b1)

    treble_g_mask = (
        np.isin(labels_g, [item[0] for item in treble_g]).astype(np.uint8) * 255
    )
    double_g_mask = (
        np.isin(labels_g, [item[0] for item in double_g]).astype(np.uint8) * 255
    )
    ell_treble = cv2.fitEllipse(
        np.column_stack(np.where(treble_g_mask > 0))[:, ::-1].astype(np.float32)
    )
    ell_double = cv2.fitEllipse(
        np.column_stack(np.where(double_g_mask > 0))[:, ::-1].astype(np.float32)
    )

    def find_interleaved_red(green_list: list, ell_ring: tuple) -> list:
        red_items = []
        for k in range(10):
            ang_prev = _cw_angle_from_top(green_list[(k - 1) % 10][2], bull_center)
            ang_curr = _cw_angle_from_top(green_list[k][2], bull_center)
            span = (ang_curr - ang_prev) % (2.0 * math.pi)
            best_cand = None
            best_err = 999.0
            for idx in range(1, num_r):
                area = stats_r[idx, cv2.CC_STAT_AREA]
                if area < 12:
                    continue
                c = centroids_r[idx]
                if np.linalg.norm(c - bull_center) < 25.0:
                    continue
                ang_c = _cw_angle_from_top(c, bull_center)
                rel = (ang_c - ang_prev) % (2.0 * math.pi)
                if 0.15 * span < rel < 0.85 * span:
                    d_ell = abs(_ellipse_normalized_dist(c, ell_ring) - 1.0)
                    if d_ell < 0.20 and d_ell < best_err:
                        best_err = d_ell
                        best_cand = (idx, int(area), c)
            red_items.append(best_cand)
        return red_items

    treble_r = find_interleaved_red(treble_g, ell_treble)
    double_r = find_interleaved_red(double_g, ell_double)

    # Resolve Sector 20 orientation shift m in {0..9}
    best_m = _score_sector_20_orientation(
        treble_g, double_g, treble_r, double_r, bull_center, lum, rg_signed, rg_abs, w, h
    )
    if best_m != 0:
        treble_g = treble_g[best_m:] + treble_g[:best_m]
        double_g = double_g[best_m:] + double_g[:best_m]
        treble_r = treble_r[best_m:] + treble_r[:best_m]
        double_r = double_r[best_m:] + double_r[:best_m]

    r_treble_mid = 0.5 * (darts.treble_outer + darts.treble_inner)
    r_double_mid = 0.5 * (darts.double_outer + darts.double_inner)

    obj_pts = [[0.0, 0.0, 0.0]]
    img_pts = [bull_center]
    for k in range(10):
        s_red = 2 * k
        ang_red = np.deg2rad(s_red * 18.0)
        if treble_r[k] is not None:
            obj_pts.append(
                [r_treble_mid * np.sin(ang_red), r_treble_mid * np.cos(ang_red), 0.0]
            )
            img_pts.append(treble_r[k][2])
        if double_r[k] is not None:
            obj_pts.append(
                [r_double_mid * np.sin(ang_red), r_double_mid * np.cos(ang_red), 0.0]
            )
            img_pts.append(double_r[k][2])

        s_green = 2 * k + 1
        ang_green = np.deg2rad(s_green * 18.0)
        obj_pts.append(
            [r_treble_mid * np.sin(ang_green), r_treble_mid * np.cos(ang_green), 0.0]
        )
        img_pts.append(treble_g[k][2])
        obj_pts.append(
            [r_double_mid * np.sin(ang_green), r_double_mid * np.cos(ang_green), 0.0]
        )
        img_pts.append(double_g[k][2])

    obj_arr = np.array(obj_pts, dtype=np.float32)
    img_arr = np.array(img_pts, dtype=np.float32)

    f_init = float(max(w, h))
    k_init = np.array(
        [[f_init, 0.0, w / 2.0], [0.0, f_init, h / 2.0], [0.0, 0.0, 1.0]],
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
    ret, mtx, dist, rvecs, tvecs = cv2.calibrateCamera(
        [obj_arr], [img_arr], (w, h), k_init, dist_init, flags=flags
    )
    rvec, tvec = rvecs[0], tvecs[0]

    # Sub-pixel spoke & concentric ring boundary refinement
    refined_3d_pts = []
    refined_2d_pts = []
    local_outer = {}
    local_treble = {}

    d_thetas = np.deg2rad(np.linspace(-1.5, 1.5, 31))
    r_samples_single = (
        np.linspace(0.22, 0.54, 14).tolist() + np.linspace(0.66, 0.91, 14).tolist()
    )
    r_samples_ring = (
        np.linspace(0.585, 0.62, 5).tolist() + np.linspace(0.96, 0.99, 5).tolist()
    )
    eps = np.deg2rad(1.2)
    r_cands_d = np.linspace(0.97, 1.035, 27)
    dr_d = 0.014
    r_cands_t = np.linspace(0.605, 0.655, 26)
    dr_t = 0.011

    for name in darts.OUTSIDE_CORNER_NAMES:
        p3d = darts.corner_positions[name].astype(np.float32)
        theta0 = math.atan2(float(p3d[0]), float(p3d[1]))
        sector_plus = int(round(np.rad2deg(theta0 + np.deg2rad(9.0)) / 18.0)) % 20
        sign_wg = 1.0 if (sector_plus % 2 == 1) else -1.0

        scores_theta = np.zeros_like(d_thetas)
        for idx_t, dt in enumerate(d_thetas):
            th = theta0 + dt
            pts_plus_s = [
                [r * math.sin(th + eps), r * math.cos(th + eps), 0.0]
                for r in r_samples_single
            ]
            pts_minus_s = [
                [r * math.sin(th - eps), r * math.cos(th - eps), 0.0]
                for r in r_samples_single
            ]
            uv_p_s = _project_3d(pts_plus_s, rvec, tvec, mtx, dist)
            uv_m_s = _project_3d(pts_minus_s, rvec, tvec, mtx, dist)
            lum_diff = _sample_bilinear(lum, uv_p_s[:, 0], uv_p_s[:, 1]) - _sample_bilinear(
                lum, uv_m_s[:, 0], uv_m_s[:, 1]
            )

            pts_plus_r = [
                [r * math.sin(th + eps), r * math.cos(th + eps), 0.0]
                for r in r_samples_ring
            ]
            pts_minus_r = [
                [r * math.sin(th - eps), r * math.cos(th - eps), 0.0]
                for r in r_samples_ring
            ]
            uv_p_r = _project_3d(pts_plus_r, rvec, tvec, mtx, dist)
            uv_m_r = _project_3d(pts_minus_r, rvec, tvec, mtx, dist)
            rg_diff = _sample_bilinear(
                rg_signed, uv_m_r[:, 0], uv_m_r[:, 1]
            ) - _sample_bilinear(rg_signed, uv_p_r[:, 0], uv_p_r[:, 1])

            scores_theta[idx_t] = (
                sign_wg * (float(np.mean(lum_diff)) + 1.5 * float(np.mean(rg_diff)))
                - 15.0 * abs(np.rad2deg(dt))
            )

        best_theta = theta0 + float(d_thetas[int(np.argmax(scores_theta))])
        th_sides = [best_theta + np.deg2rad(off) for off in (-3.0, -1.8, 1.8, 3.0)]

        scores_rd = np.zeros_like(r_cands_d)
        for idx_r, rc in enumerate(r_cands_d):
            uv_in = _project_3d(
                [
                    [(rc - dr_d) * math.sin(ts), (rc - dr_d) * math.cos(ts), 0.0]
                    for ts in th_sides
                ],
                rvec,
                tvec,
                mtx,
                dist,
            )
            uv_out = _project_3d(
                [
                    [(rc + dr_d) * math.sin(ts), (rc + dr_d) * math.cos(ts), 0.0]
                    for ts in th_sides
                ],
                rvec,
                tvec,
                mtx,
                dist,
            )
            drop_rg = float(
                np.mean(
                    _sample_bilinear(rg_abs, uv_in[:, 0], uv_in[:, 1])
                    - _sample_bilinear(rg_abs, uv_out[:, 0], uv_out[:, 1])
                )
            )
            drop_lum = float(
                np.mean(
                    _sample_bilinear(lum, uv_in[:, 0], uv_in[:, 1])
                    - _sample_bilinear(lum, uv_out[:, 0], uv_out[:, 1])
                )
            )
            scores_rd[idx_r] = drop_rg + 0.35 * drop_lum - 180.0 * abs(rc - 1.00)

        best_r_double = float(r_cands_d[int(np.argmax(scores_rd))]) + 0.004

        scores_rt = np.zeros_like(r_cands_t)
        for idx_r, rc in enumerate(r_cands_t):
            uv_in = _project_3d(
                [
                    [(rc - dr_t) * math.sin(ts), (rc - dr_t) * math.cos(ts), 0.0]
                    for ts in th_sides
                ],
                rvec,
                tvec,
                mtx,
                dist,
            )
            uv_out = _project_3d(
                [
                    [(rc + dr_t) * math.sin(ts), (rc + dr_t) * math.cos(ts), 0.0]
                    for ts in th_sides
                ],
                rvec,
                tvec,
                mtx,
                dist,
            )
            drop_rg = float(
                np.mean(
                    _sample_bilinear(rg_abs, uv_in[:, 0], uv_in[:, 1])
                    - _sample_bilinear(rg_abs, uv_out[:, 0], uv_out[:, 1])
                )
            )
            scores_rt[idx_r] = drop_rg - 180.0 * abs(rc - darts.treble_outer)

        best_r_treble = float(r_cands_t[int(np.argmax(scores_rt))]) + 0.003

        uv_outer = _project_3d(
            [[best_r_double * math.sin(best_theta), best_r_double * math.cos(best_theta), 0.0]],
            rvec,
            tvec,
            mtx,
            dist,
        )[0]
        uv_treble = _project_3d(
            [[best_r_treble * math.sin(best_theta), best_r_treble * math.cos(best_theta), 0.0]],
            rvec,
            tvec,
            mtx,
            dist,
        )[0]

        t_name = name.replace("outside", "treble")
        local_outer[name] = uv_outer
        local_treble[t_name] = uv_treble

        refined_3d_pts.append(p3d)
        refined_2d_pts.append(uv_outer)
        refined_3d_pts.append(darts.corner_positions[t_name].astype(np.float32))
        refined_2d_pts.append(uv_treble)

    # Regularize via final 40-point Constrained Planar Calibration + bounded sub-pixel snap
    try:
        _, mtx2, dist2, rvecs2, tvecs2 = cv2.calibrateCamera(
            [np.array(refined_3d_pts, dtype=np.float32)],
            [np.array(refined_2d_pts, dtype=np.float32)],
            (w, h),
            mtx.copy(),
            dist.copy(),
            flags=flags,
        )
        rvec2, tvec2 = rvecs2[0], tvecs2[0]
    except Exception:
        mtx2, dist2, rvec2, tvec2 = mtx, dist, rvec, tvec

    corners_out = []
    for name in darts.OUTSIDE_CORNER_NAMES:
        p3d = darts.corner_positions[name].astype(np.float32)
        reg_uv = _project_3d([p3d], rvec2, tvec2, mtx2, dist2)[0]
        loc_uv = local_outer[name]
        delta = loc_uv - reg_uv
        norm = float(np.linalg.norm(delta))
        if norm > 2.5:
            delta = delta * (2.5 / norm)
        final_uv = reg_uv + 0.5 * delta
        corners_out.append(
            service_pb2.Corner(
                name=name,
                image_coord=service_pb2.Coordinate(
                    x=float(final_uv[0]), y=float(final_uv[1])
                ),
            )
        )

    for t_name in darts.TREBLE_CORNER_NAMES:
        p3d = darts.corner_positions[t_name].astype(np.float32)
        reg_uv = _project_3d([p3d], rvec2, tvec2, mtx2, dist2)[0]
        loc_uv = local_treble[t_name]
        delta = loc_uv - reg_uv
        norm = float(np.linalg.norm(delta))
        if norm > 2.0:
            delta = delta * (2.0 / norm)
        final_uv = reg_uv + 0.5 * delta
        corners_out.append(
            service_pb2.Corner(
                name=t_name,
                image_coord=service_pb2.Coordinate(
                    x=float(final_uv[0]), y=float(final_uv[1])
                ),
            )
        )

    return corners_out


def _fallback_ellipse_corners(frame: np.ndarray) -> list:
    """
    Fallback geometric corner estimator if color segmentation finds fewer than 20 green blobs
    (e.g. grayscale or synthetic test frames).
    """
    if service_pb2 is None:
        return []
    h, w = frame.shape[:2]
    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY) if frame.ndim == 3 else frame
    edges = cv2.Canny(cv2.GaussianBlur(gray, (5, 5), 1.2), 50, 150)
    pts = np.column_stack(np.where(edges > 0))[:, ::-1].astype(np.float32)
    if len(pts) >= 20:
        ell = cv2.fitEllipse(pts)
        (cx, cy), (ma, MA), angle_deg = ell
        rx, ry = max(ma / 2.0, 20.0), max(MA / 2.0, 20.0)
        th = np.deg2rad(angle_deg)
    else:
        cx, cy = w / 2.0, h / 2.0
        rx = ry = min(w, h) * 0.38
        th = 0.0

    corners_out = []
    for name in darts.OUTSIDE_CORNER_NAMES:
        p3d = darts.corner_positions[name]
        bx, by = float(p3d[0]), -float(p3d[1])
        ux = cx + (bx * rx * math.cos(th) - by * ry * math.sin(th))
        uy = cy + (bx * rx * math.sin(th) + by * ry * math.cos(th))
        corners_out.append(
            service_pb2.Corner(
                name=name,
                image_coord=service_pb2.Coordinate(x=float(ux), y=float(uy)),
            )
        )
    for t_name in darts.TREBLE_CORNER_NAMES:
        p3d = darts.corner_positions[t_name]
        bx, by = float(p3d[0]), -float(p3d[1])
        ux = cx + (bx * rx * math.cos(th) - by * ry * math.sin(th))
        uy = cy + (bx * rx * math.sin(th) + by * ry * math.cos(th))
        corners_out.append(
            service_pb2.Corner(
                name=t_name,
                image_coord=service_pb2.Coordinate(x=float(ux), y=float(uy)),
            )
        )
    return corners_out
