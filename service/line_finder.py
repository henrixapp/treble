from dataclasses import dataclass, field
from typing import Optional, Dict, Any, List
from abc import ABC, abstractmethod
import cv2
import numpy as np
from sklearn.decomposition import PCA
import service.settings as settings


@dataclass
class LineCandidateResult:
    p1: Optional[np.ndarray] = None
    p2: Optional[np.ndarray] = None
    inlier_ratio: float = 0.0
    confidence: float = 0.0
    strategy_name: str = ""
    failed: bool = False
    fail_reason: str = ""
    details: Dict[str, Any] = field(default_factory=dict)


class LineFinderStrategy(ABC):
    strategy_name: str = "base"

    @abstractmethod
    def find_line(
        self,
        delta_image: Optional[np.ndarray] = None,
        points: Optional[np.ndarray] = None,
    ) -> Optional[LineCandidateResult]:
        """Find a line candidate from delta_image or explicit points."""
        pass


class BaselinePcaLineFinder(LineFinderStrategy):
    strategy_name: str = "baseline_pca"

    def __init__(
        self,
        grid_size: int = 4,
        distance_threshold: float = settings.RANSAC_DISTANCE_THRESHOLD_PX,
        min_delta_threshold: int = settings.MIN_DART_DELTA_THRESHOLD,
    ):
        self.grid_size = grid_size
        self.distance_threshold = distance_threshold
        self.min_delta_threshold = min_delta_threshold

    def find_line(
        self,
        delta_image: Optional[np.ndarray] = None,
        points: Optional[np.ndarray] = None,
    ) -> Optional[LineCandidateResult]:
        if points is None:
            if delta_image is None:
                return LineCandidateResult(
                    strategy_name=self.strategy_name,
                    failed=True,
                    fail_reason="No delta_image or explicit points provided",
                )
            _, thresh = cv2.threshold(
                delta_image, self.min_delta_threshold, 255, cv2.THRESH_BINARY
            )
            if not np.any(thresh > 0):
                return LineCandidateResult(
                    strategy_name=self.strategy_name,
                    failed=True,
                    fail_reason=f"No delta pixels above threshold (min_delta_threshold={self.min_delta_threshold})",
                )
            y_coords, x_coords = np.where(thresh > 0)
            points = np.column_stack((x_coords, y_coords))

        if points is None or len(points) == 0:
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason="No foreground points available for baseline PCA",
            )

        downsampled_points = np.unique(
            (points // self.grid_size) * self.grid_size, axis=0
        )
        if len(downsampled_points) < 2:
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=f"Insufficient downsampled points ({len(downsampled_points)} < 2) with grid_size={self.grid_size} from total {len(points)} points",
            )

        pca = PCA(n_components=1)
        pca.fit(downsampled_points)
        mean = pca.mean_
        direction = pca.components_[0]
        projected = pca.transform(points)
        p1 = mean + projected.min() * direction
        p2 = mean + projected.max() * direction

        # Calculate inlier ratio within distance_threshold
        v = points - mean
        proj = np.outer(v @ direction, direction)
        perp = v - proj
        distances = np.linalg.norm(perp, axis=1)
        inliers = distances <= self.distance_threshold
        inlier_count = int(np.sum(inliers))
        inlier_ratio = float(inlier_count / len(points))

        return LineCandidateResult(
            p1=p1,
            p2=p2,
            inlier_ratio=inlier_ratio,
            confidence=inlier_ratio,
            strategy_name=self.strategy_name,
            failed=False,
            fail_reason="",
            details={
                "num_points": len(points),
                "num_downsampled": len(downsampled_points),
                "inlier_count": inlier_count,
            },
        )


class RansacLineFinder(LineFinderStrategy):
    strategy_name: str = "ransac"

    def __init__(
        self,
        distance_threshold: float = settings.RANSAC_DISTANCE_THRESHOLD_PX,
        min_inlier_ratio: float = settings.RANSAC_MIN_INLIER_RATIO,
        max_iterations: int = settings.RANSAC_MAX_ITERATIONS,
        min_delta_threshold: int = settings.MIN_DART_DELTA_THRESHOLD,
        random_state: Optional[int] = None,
    ):
        self.distance_threshold = distance_threshold
        self.min_inlier_ratio = min_inlier_ratio
        self.max_iterations = max_iterations
        self.min_delta_threshold = min_delta_threshold
        self.random_state = random_state

    def find_line(
        self,
        delta_image: Optional[np.ndarray] = None,
        points: Optional[np.ndarray] = None,
    ) -> Optional[LineCandidateResult]:
        if points is None:
            if delta_image is None:
                return LineCandidateResult(
                    strategy_name=self.strategy_name,
                    failed=True,
                    fail_reason="No delta_image or explicit points provided",
                )
            _, thresh = cv2.threshold(
                delta_image, self.min_delta_threshold, 255, cv2.THRESH_BINARY
            )
            if not np.any(thresh > 0):
                return LineCandidateResult(
                    strategy_name=self.strategy_name,
                    failed=True,
                    fail_reason=f"No delta pixels above threshold (min_delta_threshold={self.min_delta_threshold})",
                )
            y_coords, x_coords = np.where(thresh > 0)
            points = np.column_stack((x_coords, y_coords))

        if points is None or len(points) < 2:
            n_pts = len(points) if points is not None else 0
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=f"Insufficient points for RANSAC line fit ({n_pts} < 2)",
            )

        total_points = len(points)
        best_inlier_mask = None
        max_inliers = -1
        iterations_run = 0

        rng = np.random.default_rng(self.random_state)

        for i in range(self.max_iterations):
            iterations_run += 1
            idx = rng.choice(total_points, size=2, replace=False)
            pt1, pt2 = points[idx[0]], points[idx[1]]
            direction = pt2 - pt1
            norm = np.linalg.norm(direction)
            if norm < 1e-6:
                continue
            direction = direction / norm

            v = points - pt1
            proj = np.outer(v @ direction, direction)
            perp = v - proj
            distances = np.linalg.norm(perp, axis=1)

            inliers = distances <= self.distance_threshold
            inlier_count = int(np.sum(inliers))

            if inlier_count > max_inliers:
                max_inliers = inlier_count
                best_inlier_mask = inliers

        if best_inlier_mask is None or max_inliers < 2:
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=f"RANSAC failed to find consensus line with >= 2 inliers (best max_inliers={max_inliers} out of {total_points} points in {iterations_run} iterations)",
            )

        inlier_points = points[best_inlier_mask]
        pca = PCA(n_components=1)
        pca.fit(inlier_points)
        mean = pca.mean_
        direction = pca.components_[0]

        projected_inliers = pca.transform(inlier_points)
        p1 = mean + projected_inliers.min() * direction
        p2 = mean + projected_inliers.max() * direction

        inlier_count = int(len(inlier_points))
        inlier_ratio = float(inlier_count / total_points)

        confidence = (
            inlier_ratio
            if inlier_ratio >= self.min_inlier_ratio
            else inlier_ratio * 0.5
        )

        return LineCandidateResult(
            p1=p1,
            p2=p2,
            inlier_ratio=inlier_ratio,
            confidence=confidence,
            strategy_name=self.strategy_name,
            failed=False,
            fail_reason="",
            details={
                "inlier_count": inlier_count,
                "num_points": total_points,
                "iterations": iterations_run,
            },
        )


class ContourPcaLineFinder(LineFinderStrategy):
    strategy_name: str = "contour_pca"

    def __init__(
        self,
        distance_threshold: float = settings.RANSAC_DISTANCE_THRESHOLD_PX,
        min_contour_area: float = 20.0,
        min_delta_threshold: int = settings.MIN_DART_DELTA_THRESHOLD,
    ):
        self.distance_threshold = distance_threshold
        self.min_contour_area = min_contour_area
        self.min_delta_threshold = min_delta_threshold

    def find_line(
        self,
        delta_image: Optional[np.ndarray] = None,
        points: Optional[np.ndarray] = None,
    ) -> Optional[LineCandidateResult]:
        thresh = None
        if delta_image is not None:
            _, thresh = cv2.threshold(
                delta_image, self.min_delta_threshold, 255, cv2.THRESH_BINARY
            )
            if points is None and np.any(thresh > 0):
                y_coords, x_coords = np.where(thresh > 0)
                points = np.column_stack((x_coords, y_coords))

        if points is None or len(points) == 0:
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason="No foreground points available for Contour PCA",
            )

        if thresh is None:
            max_x = int(np.max(points[:, 0])) + 1
            max_y = int(np.max(points[:, 1])) + 1
            thresh = np.zeros((max(max_y, 1), max(max_x, 1)), dtype=np.uint8)
            thresh[points[:, 1].astype(int), points[:, 0].astype(int)] = 255

        contours, _ = cv2.findContours(
            thresh, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE
        )
        if not contours:
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason="No contours found in binary threshold image",
            )

        largest_contour = max(contours, key=cv2.contourArea)
        max_area = float(cv2.contourArea(largest_contour))
        if max_area < self.min_contour_area:
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=f"Largest contour area ({max_area:.1f} px^2) below minimum threshold ({self.min_contour_area:.1f} px^2)",
            )

        contour_mask = np.zeros_like(thresh)
        cv2.drawContours(contour_mask, [largest_contour], -1, 255, thickness=cv2.FILLED)
        cy, cx = np.where(contour_mask > 0)
        contour_points = np.column_stack((cx, cy))

        if len(contour_points) < 2:
            contour_points = largest_contour.reshape(-1, 2)

        if len(contour_points) < 2:
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=f"Insufficient contour points ({len(contour_points)} < 2)",
            )

        pca = PCA(n_components=1)
        pca.fit(contour_points)
        mean = pca.mean_
        direction = pca.components_[0]

        projected = pca.transform(points)
        p1 = mean + projected.min() * direction
        p2 = mean + projected.max() * direction

        v = points - mean
        proj = np.outer(v @ direction, direction)
        perp = v - proj
        distances = np.linalg.norm(perp, axis=1)
        inliers = distances <= self.distance_threshold
        inlier_count = int(np.sum(inliers))
        inlier_ratio = float(inlier_count / len(points))

        return LineCandidateResult(
            p1=p1,
            p2=p2,
            inlier_ratio=inlier_ratio,
            confidence=inlier_ratio,
            strategy_name=self.strategy_name,
            failed=False,
            fail_reason="",
            details={
                "inlier_count": inlier_count,
                "num_points": len(points),
                "contour_area": max_area,
            },
        )


class SkeletonPcaLineFinder(LineFinderStrategy):
    strategy_name: str = "skeleton_pca"

    def __init__(
        self,
        distance_threshold: float = settings.RANSAC_DISTANCE_THRESHOLD_PX,
        dt_threshold: float = 0.5,
        min_delta_threshold: int = settings.MIN_DART_DELTA_THRESHOLD,
        board_center: Optional[np.ndarray] = None,
    ):
        self.distance_threshold = distance_threshold
        self.dt_threshold = dt_threshold
        self.min_delta_threshold = min_delta_threshold
        self.board_center = board_center

    def find_line(
        self,
        delta_image: Optional[np.ndarray] = None,
        points: Optional[np.ndarray] = None,
    ) -> Optional[LineCandidateResult]:
        thresh = None
        if delta_image is not None:
            _, thresh = cv2.threshold(
                delta_image, self.min_delta_threshold, 255, cv2.THRESH_BINARY
            )
            if points is None and np.any(thresh > 0):
                y_coords, x_coords = np.where(thresh > 0)
                points = np.column_stack((x_coords, y_coords))

        if points is None or len(points) < 2:
            n_pts = len(points) if points is not None else 0
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=f"Insufficient points for skeleton PCA ({n_pts} < 2)",
            )

        if thresh is None:
            max_x = int(np.max(points[:, 0])) + 1
            max_y = int(np.max(points[:, 1])) + 1
            thresh = np.zeros((max(max_y, 1), max(max_x, 1)), dtype=np.uint8)
            thresh[points[:, 1].astype(int), points[:, 0].astype(int)] = 255

        if not np.any(thresh > 0):
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=f"No delta pixels above threshold (min_delta_threshold={self.min_delta_threshold})",
            )

        dist = cv2.distanceTransform(thresh, cv2.DIST_L2, 5)
        max_dist = dist.max()
        if max_dist <= 0:
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason="Distance transform max distance is <= 0",
            )

        min_val = self.dt_threshold if max_dist > self.dt_threshold else 0.3 * max_dist
        ridge_mask = dist >= min_val
        ridge_y, ridge_x = np.where(ridge_mask)
        ridge_points = np.column_stack((ridge_x, ridge_y))

        if len(ridge_points) < 2:
            ridge_points = points

        pca = PCA(n_components=1)
        pca.fit(ridge_points)
        mean = pca.mean_
        direction = pca.components_[0]

        projected = pca.transform(points)
        p_min = mean + projected.min() * direction
        p_max = mean + projected.max() * direction

        if self.board_center is not None:
            if np.linalg.norm(p_min - self.board_center) < np.linalg.norm(p_max - self.board_center):
                p2, p1 = p_min, p_max
            else:
                p2, p1 = p_max, p_min
        else:
            if p_min[1] > p_max[1]:
                p2, p1 = p_min, p_max
            else:
                p2, p1 = p_max, p_min

        v = points - mean
        proj = np.outer(v @ direction, direction)
        perp = v - proj
        distances = np.linalg.norm(perp, axis=1)
        inliers = distances <= self.distance_threshold
        inlier_count = int(np.sum(inliers))
        inlier_ratio = float(inlier_count / len(points))

        return LineCandidateResult(
            p1=p1,
            p2=p2,
            inlier_ratio=inlier_ratio,
            confidence=inlier_ratio,
            strategy_name=self.strategy_name,
            failed=False,
            fail_reason="",
            details={
                "inlier_count": inlier_count,
                "num_points": len(points),
                "num_ridge_points": len(ridge_points),
                "max_dist": float(max_dist),
                "tip_point": p2,
            },
        )


class TipFirstLineFinder(LineFinderStrategy):
    strategy_name: str = "tip_first"

    def __init__(
        self,
        board_center: Optional[np.ndarray] = None,
        roi_radius: float = 35.0,
        distance_threshold: float = settings.RANSAC_DISTANCE_THRESHOLD_PX,
        min_delta_threshold: int = settings.MIN_DART_DELTA_THRESHOLD,
    ):
        self.board_center = board_center
        self.roi_radius = roi_radius
        self.distance_threshold = distance_threshold
        self.min_delta_threshold = min_delta_threshold

    def find_line(
        self,
        delta_image: Optional[np.ndarray] = None,
        points: Optional[np.ndarray] = None,
    ) -> Optional[LineCandidateResult]:
        if points is None:
            if delta_image is None:
                return LineCandidateResult(
                    strategy_name=self.strategy_name,
                    failed=True,
                    fail_reason="No delta_image or explicit points provided",
                )
            _, thresh = cv2.threshold(
                delta_image, self.min_delta_threshold, 255, cv2.THRESH_BINARY
            )
            if not np.any(thresh > 0):
                return LineCandidateResult(
                    strategy_name=self.strategy_name,
                    failed=True,
                    fail_reason=f"No delta pixels above threshold (min_delta_threshold={self.min_delta_threshold})",
                )
            y_coords, x_coords = np.where(thresh > 0)
            points = np.column_stack((x_coords, y_coords))

        if points is None or len(points) < 2:
            n_pts = len(points) if points is not None else 0
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=f"Insufficient points for tip-first line finder ({n_pts} < 2)",
            )

        if self.board_center is not None:
            dists = np.linalg.norm(points - self.board_center, axis=1)
            p2 = points[np.argmin(dists)].astype(float)
        else:
            p2 = points[np.argmax(points[:, 1])].astype(float)

        dists_to_p2 = np.linalg.norm(points - p2, axis=1)
        roi_mask = dists_to_p2 <= self.roi_radius
        roi_points = points[roi_mask]

        if len(roi_points) < 2:
            roi_points = points

        pca = PCA(n_components=1)
        pca.fit(roi_points)
        direction = pca.components_[0]

        centroid = np.mean(points, axis=0)
        v_to_flight = centroid - p2
        if np.dot(direction, v_to_flight) < 0:
            direction = -direction

        proj = (points - p2) @ direction
        max_proj = float(np.max(proj))
        p1 = p2 + max_proj * direction

        line_dir = p1 - p2
        norm = np.linalg.norm(line_dir)
        if norm > 1e-6:
            line_dir = line_dir / norm
            v = points - p2
            proj_v = np.outer(v @ line_dir, line_dir)
            perp = v - proj_v
            distances = np.linalg.norm(perp, axis=1)
            inliers = distances <= self.distance_threshold
            inlier_count = int(np.sum(inliers))
            inlier_ratio = float(inlier_count / len(points))
        else:
            inlier_count = len(points)
            inlier_ratio = 1.0

        return LineCandidateResult(
            p1=p1,
            p2=p2,
            inlier_ratio=inlier_ratio,
            confidence=inlier_ratio,
            strategy_name=self.strategy_name,
            failed=False,
            fail_reason="",
            details={
                "tip_point": p2,
                "roi_radius": self.roi_radius,
                "num_roi_points": len(roi_points),
                "num_points": len(points),
                "inlier_count": inlier_count,
            },
        )


class EnsembleLineFinder(LineFinderStrategy):
    strategy_name: str = "ensemble"

    def __init__(
        self,
        strategies: Optional[List[LineFinderStrategy]] = None,
    ):
        if strategies is None:
            self.strategies = [
                TipFirstLineFinder(),
                SkeletonPcaLineFinder(),
                RansacLineFinder(),
                BaselinePcaLineFinder(),
            ]
        else:
            self.strategies = strategies

    def find_line(
        self,
        delta_image: Optional[np.ndarray] = None,
        points: Optional[np.ndarray] = None,
    ) -> Optional[LineCandidateResult]:
        all_results: List[LineCandidateResult] = []
        valid_results: List[LineCandidateResult] = []
        for strategy in self.strategies:
            res = strategy.find_line(delta_image=delta_image, points=points)
            if res is not None:
                all_results.append(res)
                if not res.failed and res.p1 is not None and res.p2 is not None:
                    valid_results.append(res)

        candidate_lines = [
            {
                "strategy_name": res.strategy_name,
                "p1": res.p1,
                "p2": res.p2,
                "confidence": res.confidence,
                "tip_point": res.details.get("tip_point", res.p2) if res.p2 is not None else None,
                "failed": res.failed,
                "fail_reason": res.fail_reason,
            }
            for res in all_results
        ]

        if not valid_results:
            failed_reasons = [f"{r.strategy_name}: {r.fail_reason}" for r in all_results if r.failed]
            reason = f"All ensemble strategies failed ({'; '.join(failed_reasons)})" if failed_reasons else "No candidate lines found by ensemble"
            return LineCandidateResult(
                strategy_name=self.strategy_name,
                failed=True,
                fail_reason=reason,
                details={
                    "candidate_lines": candidate_lines,
                    "fail_reason": reason,
                },
            )

        sub_results = {
            res.strategy_name: {
                "inlier_ratio": res.inlier_ratio,
                "endpoints": (res.p1, res.p2),
                "failed": res.failed,
                "fail_reason": res.fail_reason,
            }
            for res in all_results
        }

        results_by_name = {res.strategy_name: res for res in valid_results}
        tip_first_cand = results_by_name.get("tip_first")
        skeleton_cand = results_by_name.get("skeleton_pca")
        ransac_cand = results_by_name.get("ransac")
        contour_cand = results_by_name.get("contour_pca")

        disagreement = True
        winning_candidate = None
        confidence = 0.0

        if tip_first_cand is not None and skeleton_cand is not None:
            v1 = tip_first_cand.p2 - tip_first_cand.p1
            v2 = skeleton_cand.p2 - skeleton_cand.p1
            norm1 = np.linalg.norm(v1)
            norm2 = np.linalg.norm(v2)

            if norm1 > 1e-6 and norm2 > 1e-6:
                cos_theta = abs(np.dot(v1, v2)) / (norm1 * norm2)
                cos_theta = np.clip(cos_theta, 0.0, 1.0)
                angle_diff = float(np.degrees(np.arccos(cos_theta)))
            else:
                angle_diff = 0.0

            tip1 = tip_first_cand.details.get("tip_point", tip_first_cand.p2)
            tip2 = skeleton_cand.details.get("tip_point", skeleton_cand.p2)
            tip_dist = float(np.linalg.norm(tip1 - tip2))

            if angle_diff < 5.0 and tip_dist < 10.0:
                disagreement = False
                winning_candidate = tip_first_cand
                confidence = max(0.95, min(1.0, 0.95 + 0.05 * winning_candidate.inlier_ratio))

        if disagreement and ransac_cand is not None and contour_cand is not None:
            v1 = ransac_cand.p2 - ransac_cand.p1
            v2 = contour_cand.p2 - contour_cand.p1
            norm1 = np.linalg.norm(v1)
            norm2 = np.linalg.norm(v2)

            if norm1 > 1e-6 and norm2 > 1e-6:
                cos_theta = abs(np.dot(v1, v2)) / (norm1 * norm2)
                cos_theta = np.clip(cos_theta, 0.0, 1.0)
                angle_diff = float(np.degrees(np.arccos(cos_theta)))
            else:
                angle_diff = 0.0

            mid1 = (ransac_cand.p1 + ransac_cand.p2) / 2.0
            mid2 = (contour_cand.p1 + contour_cand.p2) / 2.0
            centroid_dist = float(np.linalg.norm(mid1 - mid2))

            if angle_diff < 10.0 and centroid_dist < 15.0:
                disagreement = False
                winning_candidate = ransac_cand
                confidence = min(1.0, 0.9 + 0.1 * winning_candidate.inlier_ratio)

        if disagreement:
            winning_candidate = max(valid_results, key=lambda r: r.inlier_ratio)
            if winning_candidate.inlier_ratio < 0.35:
                fail_msg = (
                    f"Line disagreement between strategies; highest inlier ratio "
                    f"({winning_candidate.inlier_ratio:.2f} for '{winning_candidate.strategy_name}') "
                    f"is below threshold 0.35"
                )
                return LineCandidateResult(
                    p1=winning_candidate.p1,
                    p2=winning_candidate.p2,
                    inlier_ratio=winning_candidate.inlier_ratio,
                    confidence=0.0,
                    strategy_name=self.strategy_name,
                    failed=True,
                    fail_reason=fail_msg,
                    details={
                        "disagreement": True,
                        "winning_strategy": winning_candidate.strategy_name,
                        "sub_results": sub_results,
                        "candidate_lines": candidate_lines,
                        "fail_reason": fail_msg,
                    },
                )
            confidence = winning_candidate.inlier_ratio * 0.7

        details = dict(winning_candidate.details)
        details["disagreement"] = disagreement
        details["winning_strategy"] = winning_candidate.strategy_name
        details["sub_results"] = sub_results
        details["candidate_lines"] = candidate_lines

        return LineCandidateResult(
            p1=winning_candidate.p1,
            p2=winning_candidate.p2,
            inlier_ratio=winning_candidate.inlier_ratio,
            confidence=confidence,
            strategy_name=self.strategy_name,
            failed=False,
            fail_reason="",
            details=details,
        )


def get_line_finder_strategy(
    strategy_name: Optional[str] = None,
) -> LineFinderStrategy:
    if strategy_name is None:
        strategy_name = settings.LINE_FINDER_STRATEGY

    name = strategy_name.lower()
    if name == "ensemble":
        return EnsembleLineFinder()
    elif name == "skeleton_pca":
        return SkeletonPcaLineFinder()
    elif name == "tip_first":
        return TipFirstLineFinder()
    elif name == "ransac":
        return RansacLineFinder()
    elif name == "contour_pca":
        return ContourPcaLineFinder()
    elif name in ("baseline_pca", "pca"):
        return BaselinePcaLineFinder()
    else:
        raise ValueError(f"Unknown line finder strategy: {strategy_name}")



