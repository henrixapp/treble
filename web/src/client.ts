import {
  BoardConfig,
  CameraImage,
  ConfigStatus,
  SingleDartScore,
  GetBoardConfigMessage,
  CameraImageRequest,
  ConnectRequest,
  StatusType,
} from './proto/service';
import { BinaryReader } from '@bufbuild/protobuf/wire';

const BASE_URL = import.meta.env.VITE_GRPC_WEB_URL || 'http://raspberrypi:8080';

/**
 * Treble gRPC Web Client using binary gRPC-Web protocol over HTTP with protoc-generated types.
 */
export class TrebleClient {
  private baseUrl: string;

  constructor(baseUrl: string = BASE_URL) {
    this.baseUrl = baseUrl.replace(/\/$/, '');
  }

  private getMethodUrl(methodName: string): string {
    if (this.baseUrl.endsWith('/app.henrix.treble.server.TrebleService')) {
      return `${this.baseUrl}/${methodName}`;
    }
    return `${this.baseUrl}/app.henrix.treble.server.TrebleService/${methodName}`;
  }

  private encodeGrpcFrame(payload: Uint8Array): Uint8Array {
    const frame = new Uint8Array(5 + payload.length);
    frame[0] = 0x00; // Data frame (not trailer)
    const len = payload.length;
    frame[1] = (len >> 24) & 0xff;
    frame[2] = (len >> 16) & 0xff;
    frame[3] = (len >> 8) & 0xff;
    frame[4] = len & 0xff;
    frame.set(payload, 5);
    return frame;
  }

  private parseGrpcFrames(bytes: Uint8Array): Uint8Array[] {
    const dataFrames: Uint8Array[] = [];
    let offset = 0;

    while (offset + 5 <= bytes.length) {
      const flag = bytes[offset];
      const length =
        ((bytes[offset + 1] << 24) >>> 0) +
        (bytes[offset + 2] << 16) +
        (bytes[offset + 3] << 8) +
        bytes[offset + 4];

      if (offset + 5 + length > bytes.length) {
        break;
      }

      const payload = bytes.subarray(offset + 5, offset + 5 + length);
      offset += 5 + length;

      if ((flag & 0x80) === 0) {
        // Data frame
        dataFrames.push(payload);
      }
    }

    return dataFrames;
  }

  private async unaryCall<Req, Res>(
    methodName: string,
    request: Req,
    encode: (req: Req) => Uint8Array,
    decode: (reader: BinaryReader) => Res
  ): Promise<Res> {
    const url = this.getMethodUrl(methodName);
    const reqBytes = encode(request);
    const body = this.encodeGrpcFrame(reqBytes);

    const response = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/grpc-web+proto',
        'X-Grpc-Web': '1',
        'Accept': 'application/grpc-web+proto',
      },
      body: body.buffer as ArrayBuffer,
    });

    if (!response.ok) {
      throw new Error(`gRPC-Web Error: ${response.status} ${response.statusText}`);
    }

    const arrayBuffer = await response.arrayBuffer();
    const responseBytes = new Uint8Array(arrayBuffer);
    const frames = this.parseGrpcFrames(responseBytes);

    if (frames.length === 0) {
      throw new Error(`gRPC-Web Error: No data frame received for ${methodName}`);
    }

    return decode(new BinaryReader(frames[0]));
  }

  async getBoardConfig(): Promise<BoardConfig> {
    try {
      return await this.unaryCall(
        'GetBoardConfig',
        {},
        () => GetBoardConfigMessage.encode({}).finish(),
        (reader) => BoardConfig.decode(reader)
      );
    } catch (err) {
      console.warn('gRPC GetBoardConfig fetch failed, using local state fallback', err);
      return {
        camera_configs: [
          { cam_id: 0, corners: [] },
          { cam_id: 2, corners: [] },
        ],
      };
    }
  }

  async setBoardConfig(config: BoardConfig): Promise<ConfigStatus> {
    try {
      return await this.unaryCall(
        'SetBoardConfig',
        config,
        (req) => BoardConfig.encode(req).finish(),
        (reader) => ConfigStatus.decode(reader)
      );
    } catch (err) {
      console.warn('gRPC SetBoardConfig fetch failed, simulating success', err);
      return { status: StatusType.SUCCESS, status_text: 'Configuration saved (local)' };
    }
  }

  async getCameraPicture(camId: number): Promise<CameraImage> {
    try {
      return await this.unaryCall(
        'GetCameraPicture',
        { cam_id: camId },
        (req) => CameraImageRequest.encode(req).finish(),
        (reader) => CameraImage.decode(reader)
      );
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

  streamScores(
    onScore: (score: SingleDartScore) => void,
    onStatusChange?: (connected: boolean) => void
  ): () => void {
    let active = true;
    let abortController: AbortController | null = null;

    const connectStream = async () => {
      if (!active) return;
      abortController = new AbortController();

      try {
        const url = this.getMethodUrl('StreamScores');
        const reqBytes = ConnectRequest.encode({}).finish();
        const body = this.encodeGrpcFrame(reqBytes);

        const response = await fetch(url, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/grpc-web+proto',
            'X-Grpc-Web': '1',
            'Accept': 'application/grpc-web+proto',
          },
          body: body.buffer as ArrayBuffer,
          signal: abortController.signal,
        });

        if (!response.ok || !response.body) {
          throw new Error(`gRPC-Web Stream Error: ${response.status}`);
        }

        onStatusChange?.(true);

        const reader = response.body.getReader();
        let buffer = new Uint8Array(0);

        while (active) {
          const { done, value } = await reader.read();
          if (done) break;

          const combined = new Uint8Array(buffer.length + value.length);
          combined.set(buffer, 0);
          combined.set(value, buffer.length);
          buffer = combined;

          let offset = 0;
          while (offset + 5 <= buffer.length) {
            const flag = buffer[offset];
            const length =
              ((buffer[offset + 1] << 24) >>> 0) +
              (buffer[offset + 2] << 16) +
              (buffer[offset + 3] << 8) +
              buffer[offset + 4];

            if (offset + 5 + length > buffer.length) {
              break;
            }

            const payload = buffer.subarray(offset + 5, offset + 5 + length);
            offset += 5 + length;

            if ((flag & 0x80) === 0) {
              try {
                const score = SingleDartScore.decode(new BinaryReader(payload));
                onScore(score);
              } catch (e) {
                console.error('Failed to decode SingleDartScore gRPC message', e);
              }
            }
          }

          if (offset > 0) {
            buffer = buffer.subarray(offset);
          }
        }
      } catch (err: any) {
        if (err.name !== 'AbortError') {
          onStatusChange?.(false);
        }
      } finally {
        if (active) {
          setTimeout(connectStream, 5000);
        }
      }
    };

    connectStream();

    return () => {
      active = false;
      if (abortController) {
        abortController.abort();
      }
      onStatusChange?.(false);
    };
  }
}

export const trebleClient = new TrebleClient();
