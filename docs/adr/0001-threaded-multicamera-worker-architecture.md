# Threaded Multi-Camera Worker Architecture

## Context & Decision
The previous multi-camera pipeline executed sequential, blocking V4L2 USB camera frame reads and serial image processing loops on the main thread, while continuously encoding and persisting debug PNG images to disk. This capped system frame rates below 4 FPS across 4 cameras and caused multi-second stalls during throws. We decided to decouple frame acquisition and continuous motion tracking into dedicated background `Camera Worker` threads per `Dart Camera`, back the `Debug Ring Buffer` with an in-memory circular buffer in RAM rather than the filesystem, and trigger parallel line detection across all camera workers when motion settles.

## Status
Accepted

## Considered Options
- **Multi-process Camera Workers (`multiprocessing`)**: Rejected due to IPC overhead and complexity of sharing raw frame buffers and calibration state across processes.
- **Two-phase Synchronous `ThreadPoolExecutor` in Main Loop**: Rejected because camera readout timing jitter on the USB bus would still bottleneck the central loop.
- **Dedicated Threaded Camera Workers with In-Memory Ring Buffer**: Accepted for lightweight GIL-releasing C++ OpenCV execution, zero disk I/O during tracking, and non-blocking multi-camera coordination.

## Consequences
- Frame acquisition is non-blocking and V4L2 ring buffers are drained at the cameras' native frame rates without USB bus lockups.
- System FPS scales with camera hardware capabilities rather than being divided by the number of cameras.
- Disk writes are reserved exclusively for the permanent `Dataset Store` when valid throws are triangulated.
