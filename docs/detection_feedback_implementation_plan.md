# Implementation Plan: gRPC Detection System Feedback & Web UI Integration

## Overview

This document outlines the step-by-step implementation plan for enhancing the Treble detection system's feedback mechanisms via gRPC. The objective is to provide rich real-time feedback (system health, detection state, intermediate computer vision metadata, and on-demand debug frame inspection) to the Web UI and to future CLI/automation tools.

---

## Architectural Decisions Summary

1. **Dedicated Streaming RPCs**: Instead of a single monolithic stream, the service will expose separate, focused streaming RPCs for each data category (`StreamScores`, `StreamSystemStatus`, `StreamCvDebug`).
2. **Lightweight Metadata Streaming + Lazy Frame Retrieval**: gRPC streams continuously broadcast lightweight metadata (ray coordinates, bounding boxes, detection events, confidence scores, and frame file references). Binary image frames are **not** spammed across the stream.
3. **Debug Image Storage & Cleanup**: CV pipeline debug frames (e.g. delta images, ray intersection visualizations, ROI crops) are persisted to a managed debug directory (`debug/`) with unique `image_id` references attached to stream events. Stored debug images are automatically purged after 30 minutes.
4. **On-Demand Image Fetching Endpoint**: A dedicated RPC (`GetDebugImage`) allows the Web UI or tools to fetch binary image payloads on demand by `image_id`.
5. **Thread-Safe Multi-Topic Broadcaster**: `BoardManager` will feature a topic-based publish/subscribe event dispatcher so gRPC handlers stream events cleanly without blocking the CV processing loop.
6. **Custom React Hooks in Web UI**: Stream lifecycle and state management will be exposed via React hooks (`useStreamScores`, `useStreamSystemStatus`, `useStreamCvDebug`, `useDebugImage`).
7. **Mandatory Linter & LSP Verification**: At the end of every implementation step, modified code must undergo and pass mandatory linter and LSP / static type checking (`tsc` for TypeScript in `web/`, and Python linter/type analysis for `service/`).

---

## Architecture Diagram

```mermaid
flowchart TD
    subgraph CV Engine & Backend
        CV[CV Processing Loop] -->|Saves debug images| DIR[Debug Folder: /debug/*.jpg]
        CV -->|Publishes events| TB[Multi-Topic Broadcaster]
        TB -->|Topic: score| S1[StreamScores RPC]
        TB -->|Topic: status| S2[StreamSystemStatus RPC]
        TB -->|Topic: cv_debug| S3[StreamCvDebug RPC]
        DIR -->|Read on-demand| GI[GetDebugImage RPC]
    end

    subgraph Web UI / External Tools
        S1 -->|Score events| H1[useStreamScores]
        S2 -->|Status & FPS| H2[useStreamSystemStatus]
        S3 -->|Lightweight metadata & image_ids| H3[useStreamCvDebug]
        H3 -->|Request frame on demand| GI
        GI -->|Binary JPEG| H4[useDebugImage]
        
        H1 --> UI[Web UI / Custom Tools]
        H2 --> UI
        H3 --> UI
        H4 --> UI
    end
```

---

## 1. Protobuf Schema Updates (`service/service.proto`)

### New Message Definitions & Enums

```protobuf
// System health and pipeline state
message SystemStatus {
  enum State {
    UNINITIALIZED = 0;
    IDLE = 1;
    MOTION_DETECTED = 2;
    PROCESSING_DART = 3;
    CALIBRATING = 4;
    ERROR = 5;
  }
  State state = 1;
  float system_fps = 2;
  repeated CameraStatus camera_statuses = 3;
  string message = 4;
  int64 timestamp_ms = 5;
}

message CameraStatus {
  int32 cam_id = 1;
  bool connected = 2;
  float fps = 3;
  int32 dropped_frames = 4;
}

// Computer Vision Intermediate Metadata
message CvDebugEvent {
  string event_id = 1;
  int64 timestamp_ms = 2;
  string stage_name = 3; // e.g. "motion_mask", "triangulation", "board_fit"
  
  // Triangulation & ray details
  repeated CameraRay camera_rays = 4;
  Coordinate calculated_3d_point = 5;
  Coordinate board_2d_point = 6;
  float confidence = 7;

  // On-demand debug image reference stored on disk
  string debug_image_id = 8;
}

message CameraRay {
  int32 cam_id = 1;
  Coordinate origin = 2;
  Coordinate direction = 3;
  Line projected_line = 4;
}

message DebugImageRequest {
  string image_id = 1;
}

message StreamCvDebugRequest {
  bool include_motion_events = 1;
  bool include_triangulation = 2;
}
```

### Updated gRPC Service Definition

```protobuf
service TrebleService {
  rpc GetBoardConfig(GetBoardConfigMessage) returns (BoardConfig) {}
  rpc SetBoardConfig(BoardConfig) returns (ConfigStatus) {}
  
  // Streaming RPCs
  rpc StreamScores(ConnectRequest) returns (stream SingleDartScore) {}
  rpc StreamSystemStatus(ConnectRequest) returns (stream SystemStatus) {}
  rpc StreamCvDebug(StreamCvDebugRequest) returns (stream CvDebugEvent) {}

  // Image retrieval RPCs
  rpc GetCameraPicture(CameraImageRequest) returns (CameraImage) {}
  rpc GetDebugImage(DebugImageRequest) returns (CameraImage) {}
}
```

---

## 2. Python Backend Implementation (`service/`)

### A. Debug Frame Storage (`service/utils/debug_storage.py`)
- Create a dedicated ring-buffered debug file storage manager (e.g. `/tmp/treble_debug/` or `service/debug/`).
- Auto-clean old debug images older than 30 minutes (or past a maximum file buffer threshold).
- Function: `save_debug_frame(image: np.ndarray, prefix: str) -> str (image_id)`.

### B. Multi-Topic Broadcaster (`service/board_manager.py`)
- Refactor queue registration into a `TopicBroadcaster` class.
- Topics: `"scores"`, `"status"`, `"cv_debug"`.
- Allow gRPC handler threads to subscribe to specific topics.
- Method `broadcast(topic, payload)` safely enqueues items for all subscribed listeners of that topic.

### C. Server Handlers (`service/server.py`)
- Implement `StreamSystemStatus(request, context)` yielding status updates at 1–2 Hz or on state transitions.
- Implement `StreamCvDebug(request, request)` yielding lightweight `CvDebugEvent` messages whenever dart detection pipelines execute.
- Implement `GetDebugImage(request, context)` to read the stored file by `image_id` from the debug storage directory and stream back `CameraImage`.

---

## 3. Web UI Implementation (`web/`)

### A. Proto Generation
- Proto compilation for TypeScript is handled automatically by the web package build script (`npm run build` triggers `npm run proto`).

### B. Client Methods (`web/src/client.ts`)
- Add gRPC Web methods:
  - `streamSystemStatus(onStatus: (status: SystemStatus) => void): () => void`
  - `streamCvDebug(onRequest: StreamCvDebugRequest, onEvent: (event: CvDebugEvent) => void): () => void`
  - `getDebugImage(imageId: string): Promise<CameraImage>`

### C. Custom React Hooks (`web/src/hooks/`)
- `useStreamSystemStatus()`: Exposes `status`, `connected`, `systemFps`.
- `useStreamCvDebug(options)`: Exposes array of recent `CvDebugEvent`s, active rays, and 2D/3D points.
- `useDebugImage(imageId)`: Lazily fetches and caches binary debug image blob URLs for rendering in components.

### D. UI Debug & Feedback Components (`web/src/components/`)
- **SystemStatusBadge**: Header component displaying engine state (IDLE / MOTION / PROCESSING), camera FPS, and connection indicators.
- **CvPipelineVisualizer**: Canvas overlay showing projected rays, detected dart coordinates, and confidence scores.
- **DebugFrameViewer**: Modal or sidebar component that loads debug frames on-demand when a user clicks on a `CvDebugEvent` timeline item.

---

## 4. Guidelines for Future Tools & Extensibility

Future CLI applications, Python scripts, or analytics tools can easily tap into the detection system:

1. **Python CLI / Debugger**: Can use `StreamCvDebug` to log ray intersections and save local datasets.
2. **Third-Party Integrations**: Can stream score events using `StreamScores` or monitor hardware health via `StreamSystemStatus`.
3. **Automated Testing & Calibration Tools**: Can listen to `StreamCvDebug` and fetch `GetDebugImage` to build test fixtures and benchmark detection accuracy.

---

## Step-by-Step Implementation Phase Checklist

- [ ] **Phase 1: Proto Schema Expansion**
  - Update `service/service.proto` with new messages and RPCs.
  - Proto generation for web UI is automatically executed via the build script (`npm run build`).
  - **LSP / Linter Check**: Verify generated TypeScript and Python proto bindings compile cleanly without type or syntax errors.
- [ ] **Phase 2: Backend Infrastructure**
  - Implement `DebugStorageManager` for saving debug images on disk (with 30-minute auto-purge).
  - Implement `TopicBroadcaster` in `board_manager.py`.
  - Wire streaming handlers and `GetDebugImage` endpoint into `server.py`.
  - **LSP / Linter Check**: Run Python linter and static analysis on all updated files in `service/`.
- [ ] **Phase 3: Web UI Integration**
  - Update `client.ts` with new gRPC-web calls.
  - Create React hooks (`useStreamSystemStatus`, `useStreamCvDebug`, `useDebugImage`).
  - Build UI feedback badges and debug inspection components.
  - **LSP / Linter Check**: Execute `npx tsc --noEmit` and React linter in `web/` to verify zero type errors or broken references.
- [ ] **Phase 4: Verification & Testing**
  - Run server and verify streaming endpoints using client tests.
  - Test lazy image fetching from Web UI.
  - **Final Gate Check**: Re-run full linter and LSP checks across both `service/` and `web/` projects before declaring step completion.
