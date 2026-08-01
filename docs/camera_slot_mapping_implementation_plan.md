# Implementation Plan: USB Slot-Based Camera Identification and Calibration Storage

## Overview
This plan details the changes required to transition `treble` from referencing camera devices by `/dev/videoX` integer indices (e.g. `0`, `2`) to using persistent USB port topological slot identifiers (e.g. `"1-1.2"`) derived via `udevadm info --attribute-walk`.

---

## 1. Architectural & Design Decisions

1. **USB Slot Resolution**:
   - Helper function `get_camera_usb_slot(device_path_or_id: str) -> str`:
     Executes `udevadm info --attribute-walk --name=/dev/videoX` (or inspects `/sys/class/video4linux/videoX/device`) to walk up sysfs parent devices.
     Extracts the parent USB device kernel topology string matching pattern `\d+-\d+(\.\d+)*` (e.g. `"1-1.2"`), ignoring interface suffixes (e.g. `:1.0`) and node names (e.g. `video0`).
   - Fallback: If `udevadm` resolution fails (e.g. in virtualized test environments), fallback gracefully to `"cam_" + str(device_id)`.

2. **Protobuf Definitions (`service/service.proto` and `web/service.proto`)**:
   - Update `cam_id` field types from `int32` to `string` in:
     - `message CameraConfig { string cam_id = 1; ... }`
     - `message CameraImageRequest { string cam_id = 1; }`
     - `message CameraImage { string cam_id = 1; ... }`
     - `message CameraStatus { string cam_id = 1; ... }`
     - `message CameraRay { string cam_id = 1; ... }`

3. **Calibration File Naming in `service/board_manager.py`**:
   - Store files in `settings.CONFIG_DIR` using sanitized slot strings:
     - `cam_{slot_id}.mtx.npy`
     - `cam_{slot_id}.dist.npy`
     - `cam_{slot_id}.tvec.npy`
     - `cam_{slot_id}.rvec.npy`
     - `cam_{slot_id}.cfg.json`
   - Unsafe filename characters in `slot_id` (e.g., `/` or `:`) are sanitized to `_`.

4. **Server Initialization (`service/server.py` & `service/board_manager.py`)**:
   - `server.py` continues accepting CLI arguments (e.g., `/dev/video0`, `0`, or slot strings).
   - Upon startup, `BoardManager` maps provided CLI arguments to their corresponding V4L2 device index (for OpenCV `cv2.VideoCapture`) while indexing all internal `DartCamera` instances by their USB `slot_id` string key.

5. **Web Frontend (`web/src/`)**:
   - Update `client.ts`, `CameraCalibrator.vue`, `CameraGrid.vue`, `CvDebugViewer.vue`, and protobuf generated bindings to handle `cam_id` as a string (`"1-1.2"`).

---

## 2. Detailed Implementation Steps

### Phase 1: USB Utility Helper & Protobuf Updates
- [ ] **Create `service/utils/udev.py`**:
  Implement `get_camera_usb_slot(dev_spec: str | int) -> str` using `subprocess` with `udevadm info --attribute-walk --name=/dev/videoX`.
- [ ] **Update Protobuf Schemas**:
  Modify `service/service.proto` and copy to `web/service.proto` changing `cam_id` to `string`.
  Re-generate Python protobuf code (`service_pb2.py`, `service_pb2_grpc.py`).

### Phase 2: Backend `board_manager.py` & `server.py`
- [ ] **Refactor `DartCamera` & `BoardManager`**:
  - Update `DartCamera.__init__` to accept `slot_id` (string) and `v4l2_device` (int or dev path).
  - Update file path strings in `DartCamera` for calibration: `cam_{slot_id}.mtx.npy`, etc.
  - Update `BoardManager` `self.cameras` dictionary keys to use `slot_id` strings.
  - Update gRPC endpoints in `TrebleServer` (`server.py`) to validate and look up `cam_id` string requests.

### Phase 3: Web Frontend & gRPC-Web Client
- [ ] **Update Vue Components & Client**:
  - Update `web/src/client.ts` methods to accept `camId: string`.
  - Update `web/src/components/CameraCalibrator.vue` and `CameraGrid.vue` for string camera IDs.
  - Test building web client with `npm run build` inside `web/`.

### Phase 4: Verification & Tests
- [ ] **Update Unit Tests**:
  - Update `service/test_grpc_web_proxy.py` to use string `cam_id` (e.g., `"1-1.2"`).
  - Run `python -m unittest service/test_grpc_web_proxy.py`.
- [ ] **Post-Build Cleanup**:
  - Per user rules: Run `rm -rf web/{dist,node_modules}` after building.

---

## 3. Risk Assessment & Mitigations

| Risk | Impact | Mitigation |
| :--- | :--- | :--- |
| `udevadm` not available in container/test environments | High | Fallback helper returns `dev_spec` string if `udevadm` is absent or fails |
| Breaking web client camera selection | Medium | Regenerate client types & update Vue state to handle string camera IDs dynamically |
| Calibration file format migration | Low | Old integer filenames (e.g., `cam0.mtx.npy`) can be manually renamed or re-calibrated per slot |
