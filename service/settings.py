import os

OVERMOTION_TIME = float(os.environ.get("TREBLE_OVERMOTION_TIME", 3.0))
CONSENSUS_THRESHOLD = int(os.environ.get("TREBLE_CONSENSUS_THRESHOLD", 2))
MOTION_SUCCESS_TIME = float(os.environ.get("TREBLE_MOTION_SUCCESS_TIME", 0.25))
MAX_PERCENT_CHANGE = float(os.environ.get("TREBLE_MAX_PERCENT_CHANGE", 12.0))
MIN_PIXEL_CHANGE = int(os.environ.get("TREBLE_MIN_PIXEL_CHANGE", 300))
MIN_DART_DELTA_THRESHOLD = int(os.environ.get("TREBLE_MIN_DART_DELTA_THRESHOLD", 30))
CAMERA_WIDTH = int(os.environ.get("TREBLE_CAMERA_WIDTH", 1280))
CAMERA_HEIGHT = int(os.environ.get("TREBLE_CAMERA_HEIGHT", 720))

_default_config = os.path.expanduser("~/.treble")
_default_debug = os.path.expanduser("~/treble")

CONFIG_DIR = os.environ.get("TREBLE_CONFIG_DIR", _default_config)
DEBUG_DIR = os.environ.get("TREBLE_DEBUG_DIR", _default_debug)

DART_MIN_LENGTH_PX = int(os.environ.get("TREBLE_MIN_LENGTH_PX", 80))
DART_MAX_LENGTH_PX = int(os.environ.get("TREBLE_MAX_LENGTH_PX", 350))

LINE_FINDER_STRATEGY = os.environ.get("TREBLE_LINE_FINDER_STRATEGY", "ensemble")
RANSAC_DISTANCE_THRESHOLD_PX = float(os.environ.get("TREBLE_RANSAC_DISTANCE_THRESHOLD_PX", 3.0))
RANSAC_MIN_INLIER_RATIO = float(os.environ.get("TREBLE_RANSAC_MIN_INLIER_RATIO", 0.35))
RANSAC_MAX_ITERATIONS = int(os.environ.get("TREBLE_RANSAC_MAX_ITERATIONS", 100))
TRIANGULATION_MAX_REPROJECTION_ERROR_PX = float(os.environ.get("TREBLE_TRIANGULATION_MAX_REPROJECTION_ERROR_PX", 12.0))
TREBLE_MASK_BUFFER_PX = int(os.environ.get("TREBLE_MASK_BUFFER_PX", 40))


