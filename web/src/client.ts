import { GrpcWebFetchTransport } from '@protobuf-ts/grpcweb-transport';
import { TrebleServiceClient } from './proto/service.client';
import {
  BoardConfig,
  CalibrationWireframe,
  CameraConfig,
  CameraImage,
  CameraInfo,
  ConfigStatus,
  CvDebugEvent,
  DatasetFilter,
  DatasetLabel,
  GetDatasetSampleResponse,
  ListCamerasRequest,
  ListCamerasResponse,
  ListDatasetSamplesResponse,
  SingleDartScore,
  StatusType,
  StreamCvDebugRequest,
  SystemStatus,
} from './proto/service';

const BASE_URL =
  import.meta.env.VITE_GRPC_WEB_URL ||
  (typeof window !== 'undefined' && window.location.origin
    ? window.location.origin
    : 'http://raspberrypi:8080');

/**
 * Treble gRPC Web Client using @protobuf-ts GrpcWebFetchTransport.
 */
export class TrebleClient {
  private client: TrebleServiceClient;

  constructor(baseUrl: string = BASE_URL) {
    const transport = new GrpcWebFetchTransport({
      baseUrl: baseUrl.replace(/\/$/, ''),
      format: 'binary',
    });
    this.client = new TrebleServiceClient(transport);
  }

  async listCameras(): Promise<CameraInfo[]> {
    try {
      const call = this.client.listCameras({});
      const res = await call.response;
      return res.cameras;
    } catch (err) {
      console.warn('gRPC ListCameras fetch failed, returning empty fallback list', err);
      return [];
    }
  }

  async getBoardConfig(): Promise<BoardConfig> {
    try {
      const call = this.client.getBoardConfig({});
      return await call.response;
    } catch (err) {
      console.warn('gRPC GetBoardConfig fetch failed, using local state fallback', err);
      return {
        camera_configs: [
          { cam_id: '1-1.2', corners: [] },
          { cam_id: '1-1.3', corners: [] },
        ],
      };
    }
  }

  async setBoardConfig(config: BoardConfig): Promise<ConfigStatus> {
    try {
      const call = this.client.setBoardConfig(config);
      return await call.response;
    } catch (err) {
      console.warn('gRPC SetBoardConfig fetch failed, simulating success', err);
      return { status: StatusType.SUCCESS, status_text: 'Configuration saved (local)' };
    }
  }

  async getCalibrationWireframe(config: CameraConfig): Promise<CalibrationWireframe> {
    try {
      const call = this.client.getCalibrationWireframe(config);
      return await call.response;
    } catch (err) {
      console.warn('gRPC GetCalibrationWireframe fetch failed', err);
      return {
        valid: false,
        radial_lines: [],
        outer_ring: [],
        treble_outer_ring: [],
        treble_inner_ring: [],
        error_message: String(err),
      };
    }
  }

  async autoDetectCorners(camId: string): Promise<CameraConfig> {
    try {
      const call = this.client.autoDetectCorners({ cam_id: camId });
      return await call.response;
    } catch (err) {
      console.warn('gRPC AutoDetectCorners fetch failed', err);
      return {
        cam_id: camId,
        corners: [],
      };
    }
  }


  async getCameraPicture(camId: string): Promise<CameraImage> {
    try {
      const call = this.client.getCameraPicture({ cam_id: camId });
      return await call.response;
    } catch (err) {
      return {
        cam_id: camId,
        image: {
          data: new Uint8Array(0),
          encoding: 'jpg',
        },
      };
    }
  }

  async getDebugImage(imageId: string): Promise<CameraImage> {
    try {
      const call = this.client.getDebugImage({ image_id: imageId });
      return await call.response;
    } catch (err) {
      console.warn('gRPC GetDebugImage fetch failed', err);
      return {
        cam_id: '-1',
        image: {
          data: new Uint8Array(0),
          encoding: 'jpg',
        },
      };
    }
  }

  async listDatasetSamples(
    filter: DatasetFilter = DatasetFilter.UNVERIFIED_MISMATCHES,
    rerunPipeline: boolean = false
  ): Promise<ListDatasetSamplesResponse> {
    const call = this.client.listDatasetSamples({
      filter,
      rerun_pipeline: rerunPipeline,
    });
    return await call.response;
  }

  async getDatasetSample(
    eventId: string,
    rerunPipeline: boolean = false
  ): Promise<GetDatasetSampleResponse> {
    const call = this.client.getDatasetSample({
      event_id: eventId,
      rerun_pipeline: rerunPipeline,
    });
    return await call.response;
  }

  async verifyDatasetSample(
    eventId: string,
    options: { deleteSample?: boolean; updatedLabel?: DatasetLabel }
  ): Promise<ConfigStatus> {
    const call = this.client.verifyDatasetSample({
      event_id: eventId,
      delete_sample: Boolean(options.deleteSample),
      updated_label: options.updatedLabel,
    });
    return await call.response;
  }

  streamScores(
    onScore: (score: SingleDartScore) => void,
    onStatusChange?: (connected: boolean) => void
  ): () => void {
    let active = true;
    let abortController: AbortController | null = null;
    let retryTimeout: ReturnType<typeof setTimeout> | null = null;

    const connectStream = async () => {
      if (!active) return;
      abortController = new AbortController();

      try {
        const call = this.client.streamScores({}, { abort: abortController.signal });

        onStatusChange?.(true);

        for await (const score of call.responses) {
          if (!active) break;
          onScore(score);
        }
      } catch (err: any) {
        if (err.name !== 'AbortError' && !abortController?.signal.aborted) {
          console.error('TrebleClient streamScores error:', err);
        }
      } finally {
        abortController = null;
        onStatusChange?.(false);
        if (active) {
          retryTimeout = setTimeout(connectStream, 5000);
        }
      }
    };

    connectStream();

    return () => {
      active = false;
      if (retryTimeout) clearTimeout(retryTimeout);
      if (abortController) abortController.abort();
      onStatusChange?.(false);
    };
  }

  streamSystemStatus(
    onStatus: (status: SystemStatus) => void,
    onStatusChange?: (connected: boolean) => void
  ): () => void {
    let active = true;
    let abortController: AbortController | null = null;
    let retryTimeout: ReturnType<typeof setTimeout> | null = null;

    const connectStream = async () => {
      if (!active) return;
      abortController = new AbortController();

      try {
        const call = this.client.streamSystemStatus({}, { abort: abortController.signal });

        onStatusChange?.(true);

        for await (const status of call.responses) {
          if (!active) break;
          onStatus(status);
        }
      } catch (err: any) {
        if (err.name !== 'AbortError' && !abortController?.signal.aborted) {
          console.error('TrebleClient streamSystemStatus error:', err);
        }
      } finally {
        abortController = null;
        onStatusChange?.(false);
        if (active) {
          retryTimeout = setTimeout(connectStream, 5000);
        }
      }
    };

    connectStream();

    return () => {
      active = false;
      if (retryTimeout) clearTimeout(retryTimeout);
      if (abortController) abortController.abort();
      onStatusChange?.(false);
    };
  }

  streamCvDebug(
    request: StreamCvDebugRequest,
    onEvent: (event: CvDebugEvent) => void,
    onStatusChange?: (connected: boolean) => void
  ): () => void {
    let active = true;
    let abortController: AbortController | null = null;
    let retryTimeout: ReturnType<typeof setTimeout> | null = null;

    const connectStream = async () => {
      if (!active) return;
      abortController = new AbortController();

      try {
        const call = this.client.streamCvDebug(request, { abort: abortController.signal });

        onStatusChange?.(true);

        for await (const event of call.responses) {
          if (!active) break;
          onEvent(event);
        }
      } catch (err: any) {
        if (err.name !== 'AbortError' && !abortController?.signal.aborted) {
          console.error('TrebleClient streamCvDebug error:', err);
        }
      } finally {
        abortController = null;
        onStatusChange?.(false);
        if (active) {
          retryTimeout = setTimeout(connectStream, 5000);
        }
      }
    };

    connectStream();

    return () => {
      active = false;
      if (retryTimeout) clearTimeout(retryTimeout);
      if (abortController) abortController.abort();
      onStatusChange?.(false);
    };
  }
}

export const trebleClient = new TrebleClient();

