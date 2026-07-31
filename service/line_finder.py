from dataclasses import dataclass, field
from typing import Optional, Dict, Any, List
from abc import ABC, abstractmethod
import cv2
import numpy as np
from sklearn.decomposition import PCA
import service.settings as settings


@dataclass
class LineCandidateResult:
    p1: np.ndarray
    p2: np.ndarray
    inlier_ratio: float
    confidence: float
    strategy_name: str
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
                return None
            _, thresh = cv2.threshold(
                delta_image, self.min_delta_threshold, 255, cv2.THRESH_BINARY
            )
            if not np.any(thresh > 0):
                return None
            y_coords, x_coords = np.where(thresh > 0)
            points = np.column_stack((x_coords, y_coords))

        if points is None or len(points) == 0:
            return None

        downsampled_points = np.unique(
            (points // self.grid_size) * self.grid_size, axis=0
        )
        if len(downsampled_points) < 2:
            return None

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
                return None
            _, thresh = cv2.threshold(
                delta_image, self.min_delta_threshold, 255, cv2.THRESH_BINARY
            )
            if not np.any(thresh > 0):
                return None
            y_coords, x_coords = np.where(thresh > 0)
            points = np.column_stack((x_coords, y_coords))

        if points is None or len(points) < 2:
            return None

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
            return None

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
            return None

        if thresh is None:
            max_x = int(np.max(points[:, 0])) + 1
            max_y = int(np.max(points[:, 1])) + 1
            thresh = np.zeros((max(max_y, 1), max(max_x, 1)), dtype=np.uint8)
            thresh[points[:, 1].astype(int), points[:, 0].astype(int)] = 255

        contours, _ = cv2.findContours(
            thresh, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE
        )
        if not contours:
            return None

        largest_contour = max(contours, key=cv2.contourArea)
        max_area = float(cv2.contourArea(largest_contour))
        if max_area < self.min_contour_area:
            return None

        contour_mask = np.zeros_like(thresh)
        cv2.drawContours(contour_mask, [largest_contour], -1, 255, thickness=cv2.FILLED)
        cy, cx = np.where(contour_mask > 0)
        contour_points = np.column_stack((cx, cy))

        if len(contour_points) < 2:
            contour_points = largest_contour.reshape(-1, 2)

        if len(contour_points) < 2:
            return None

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
            details={
                "inlier_count": inlier_count,
                "num_points": len(points),
                "contour_area": max_area,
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
                RansacLineFinder(),
                ContourPcaLineFinder(),
                BaselinePcaLineFinder(),
            ]
        else:
            self.strategies = strategies

    def find_line(
        self,
        delta_image: Optional[np.ndarray] = None,
        points: Optional[np.ndarray] = None,
    ) -> Optional[LineCandidateResult]:
        valid_results: List[LineCandidateResult] = []
        for strategy in self.strategies:
            res = strategy.find_line(delta_image=delta_image, points=points)
            if res is not None:
                valid_results.append(res)

        if not valid_results:
            return None

        sub_results = {
            res.strategy_name: {
                "inlier_ratio": res.inlier_ratio,
                "endpoints": (res.p1, res.p2),
            }
            for res in valid_results
        }

        results_by_name = {res.strategy_name: res for res in valid_results}
        ransac_cand = results_by_name.get("ransac")
        contour_cand = results_by_name.get("contour_pca")

        disagreement = True
        winning_candidate = None
        confidence = 0.0

        if ransac_cand is not None and contour_cand is not None:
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
                return None
            confidence = winning_candidate.inlier_ratio * 0.7

        details = dict(winning_candidate.details)
        details["disagreement"] = disagreement
        details["winning_strategy"] = winning_candidate.strategy_name
        details["sub_results"] = sub_results

        return LineCandidateResult(
            p1=winning_candidate.p1,
            p2=winning_candidate.p2,
            inlier_ratio=winning_candidate.inlier_ratio,
            confidence=confidence,
            strategy_name=self.strategy_name,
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
    elif name == "ransac":
        return RansacLineFinder()
    elif name == "contour_pca":
        return ContourPcaLineFinder()
    elif name in ("baseline_pca", "pca"):
        return BaselinePcaLineFinder()
    else:
        raise ValueError(f"Unknown line finder strategy: {strategy_name}")


