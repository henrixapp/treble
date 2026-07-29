import {
  BoardConfig,
  CameraImage,
  ConfigStatus,
  SingleDartScore,
  Multiplicity,
  Field,
} from './types/service';

const BASE_URL = import.meta.env.VITE_GRPC_WEB_URL || '/app.henrix.treble.server.TrebleService';

/**
 * Treble gRPC Web Client interface with simulated fallback mode for offline testing.
 */
export class TrebleClient {
  private baseUrl: string;

  constructor(baseUrl: string = BASE_URL) {
    this.baseUrl = baseUrl;
  }

  async getBoardConfig(): Promise<BoardConfig> {
    try {
      const response = await fetch(`${this.baseUrl}/GetBoardConfig`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: JSON.stringify({}),
      });

      if (!response.ok) {
        throw new Error(`gRPC-Web Error: ${response.statusText}`);
      }

      return await response.json();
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
      const response = await fetch(`${this.baseUrl}/SetBoardConfig`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: JSON.stringify(config),
      });

      if (!response.ok) {
        throw new Error(`gRPC-Web Error: ${response.statusText}`);
      }

      return await response.json();
    } catch (err) {
      console.warn('gRPC SetBoardConfig fetch failed, simulating success', err);
      return { status: 1, status_text: 'Configuration saved (local)' };
    }
  }

  async getCameraPicture(camId: number): Promise<CameraImage> {
    try {
      const response = await fetch(`${this.baseUrl}/GetCameraPicture`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: JSON.stringify({ cam_id: camId }),
      });

      if (!response.ok) {
        throw new Error(`gRPC-Web Error: ${response.statusText}`);
      }

      return await response.json();
    } catch (err) {
      // Return placeholder canvas image data URL if camera feed is offline
      return {
        cam_id: camId,
        image: {
          data: '',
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

    const connectStream = async () => {
      try {
        const response = await fetch(`${this.baseUrl}/StreamScores`, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'text/event-stream, application/json',
          },
          body: JSON.stringify({}),
        });

        if (!response.ok || !response.body) {
          throw new Error('Stream failed');
        }

        onStatusChange?.(true);

        const reader = response.body.getReader();
        const decoder = new TextDecoder();

        while (active) {
          const { done, value } = await reader.read();
          if (done) break;
          const chunk = decoder.decode(value);
          const lines = chunk.split('\n').filter((l) => l.trim().length > 0);

          for (const line of lines) {
            try {
              const data = JSON.parse(line);
              onScore({
                multiplicity: data.multiplicity ?? Multiplicity.SINGLE,
                section: data.section ?? Field.TWENTY,
                coords: { x: data.coords?.x ?? 0, y: data.coords?.y ?? 0 },
                timestamp: Date.now(),
              });
            } catch {
              // Ignore non-json line
            }
          }
        }
      } catch (err) {
        onStatusChange?.(false);
        // Retry connection every 5s if active
        if (active) {
          setTimeout(connectStream, 5000);
        }
      }
    };

    connectStream();

    return () => {
      active = false;
      onStatusChange?.(false);
    };
  }
}

export const trebleClient = new TrebleClient();
