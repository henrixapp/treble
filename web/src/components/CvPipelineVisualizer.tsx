import React, { useRef, useEffect } from 'react';
import { CvDebugEvent } from '../proto/service';
import { Activity, Layers, Target, Eye, Compass, ShieldAlert } from 'lucide-react';

interface CvPipelineVisualizerProps {
  events: CvDebugEvent[];
  selectedEvent: CvDebugEvent | null;
  onSelectEvent: (event: CvDebugEvent) => void;
  onInspectImage?: (imageId: string) => void;
}

export const CvPipelineVisualizer: React.FC<CvPipelineVisualizerProps> = ({
  events,
  selectedEvent,
  onSelectEvent,
  onInspectImage,
}) => {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  const activeEvent = selectedEvent || (events.length > 0 ? events[events.length - 1] : null);

  // Draw dartboard and projected rays/points on canvas
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;

    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const width = canvas.width;
    const height = canvas.height;
    const centerX = width / 2;
    const centerY = height / 2;
    const radius = Math.min(width, height) * 0.4;

    // Clear background
    ctx.fillStyle = '#0B0E14';
    ctx.fillRect(0, 0, width, height);

    // Draw grid lines
    ctx.strokeStyle = '#1E2532';
    ctx.lineWidth = 1;
    for (let x = 0; x < width; x += 40) {
      ctx.beginPath();
      ctx.moveTo(x, 0);
      ctx.lineTo(x, height);
      ctx.stroke();
    }
    for (let y = 0; y < height; y += 40) {
      ctx.beginPath();
      ctx.moveTo(0, y);
      ctx.lineTo(width, y);
      ctx.stroke();
    }

    // Draw Dartboard concentric rings
    ctx.lineWidth = 2;

    // Outer double ring (170mm approx)
    ctx.beginPath();
    ctx.arc(centerX, centerY, radius, 0, 2 * Math.PI);
    ctx.strokeStyle = '#262E3E';
    ctx.stroke();

    // Treble ring (~107mm)
    ctx.beginPath();
    ctx.arc(centerX, centerY, radius * 0.63, 0, 2 * Math.PI);
    ctx.strokeStyle = '#1E2532';
    ctx.stroke();

    // Outer bull (~16mm)
    ctx.beginPath();
    ctx.arc(centerX, centerY, radius * 0.1, 0, 2 * Math.PI);
    ctx.strokeStyle = '#10B981';
    ctx.stroke();

    // Bullseye (~6.35mm)
    ctx.beginPath();
    ctx.arc(centerX, centerY, radius * 0.04, 0, 2 * Math.PI);
    ctx.fillStyle = '#EF4444';
    ctx.fill();

    // Crosshairs
    ctx.beginPath();
    ctx.moveTo(centerX - radius - 15, centerY);
    ctx.lineTo(centerX + radius + 15, centerY);
    ctx.moveTo(centerX, centerY - radius - 15);
    ctx.lineTo(centerX, centerY + radius + 15);
    ctx.strokeStyle = 'rgba(0, 242, 254, 0.25)';
    ctx.lineWidth = 1;
    ctx.stroke();

    if (!activeEvent) {
      ctx.fillStyle = '#6B7280';
      ctx.font = '13px JetBrains Mono, monospace';
      ctx.textAlign = 'center';
      ctx.fillText('Awaiting CV Debug Events...', centerX, centerY + radius + 35);
      return;
    }

    const scale = radius / 170; // Map mm to pixels (170mm is outer double ring radius)

    // Draw camera projected rays
    if (activeEvent.camera_rays && activeEvent.camera_rays.length > 0) {
      const rayColors = ['#00F2FE', '#4FACFE', '#A855F7', '#F59E0B'];

      activeEvent.camera_rays.forEach((ray, idx) => {
        const color = rayColors[idx % rayColors.length];

        if (ray.projected_line?.a && ray.projected_line?.b) {
          const x1 = centerX + ray.projected_line.a.x * scale;
          const y1 = centerY - ray.projected_line.a.y * scale;
          const x2 = centerX + ray.projected_line.b.x * scale;
          const y2 = centerY - ray.projected_line.b.y * scale;

          ctx.beginPath();
          ctx.moveTo(x1, y1);
          ctx.lineTo(x2, y2);
          ctx.strokeStyle = color;
          ctx.lineWidth = 2;
          ctx.setLineDash([4, 4]);
          ctx.stroke();
          ctx.setLineDash([]);

          // Ray camera label
          ctx.fillStyle = color;
          ctx.font = '10px JetBrains Mono, monospace';
          ctx.textAlign = 'left';
          ctx.fillText(`Cam ${ray.cam_id}`, x1 + 5, y1 - 5);
        }
      });
    }

    // Draw 2D Board Point
    if (activeEvent.board_2d_point) {
      const px = centerX + activeEvent.board_2d_point.x * scale;
      const py = centerY - activeEvent.board_2d_point.y * scale;

      // Outer glow pulse
      ctx.beginPath();
      ctx.arc(px, py, 14, 0, 2 * Math.PI);
      ctx.fillStyle = 'rgba(0, 242, 254, 0.2)';
      ctx.fill();

      // Dart point circle
      ctx.beginPath();
      ctx.arc(px, py, 6, 0, 2 * Math.PI);
      ctx.fillStyle = '#00F2FE';
      ctx.fill();
      ctx.strokeStyle = '#FFFFFF';
      ctx.lineWidth = 2;
      ctx.stroke();

      // Coordinates text
      ctx.fillStyle = '#00F2FE';
      ctx.font = '11px JetBrains Mono, monospace';
      ctx.textAlign = 'center';
      ctx.fillText(
        `(${activeEvent.board_2d_point.x.toFixed(1)}, ${activeEvent.board_2d_point.y.toFixed(1)})mm`,
        px,
        py - 12
      );
    }
  }, [activeEvent]);

  const confidencePercent = activeEvent ? Math.round(activeEvent.confidence * 100) : 0;
  const confidenceColor =
    confidencePercent > 80 ? '#10B981' : confidencePercent > 50 ? '#F59E0B' : '#EF4444';

  return (
    <div className="card cv-pipeline-visualizer">
      <div className="card-header">
        <h3 className="card-title">
          <Layers className="icon" />
          CV Pipeline Visualizer
        </h3>
        {activeEvent && (
          <span
            style={{
              padding: '0.25rem 0.6rem',
              borderRadius: '6px',
              background: 'rgba(0, 242, 254, 0.1)',
              border: '1px solid rgba(0, 242, 254, 0.3)',
              color: 'var(--accent-cyan)',
              fontSize: '0.75rem',
              fontWeight: 600,
              fontFamily: 'var(--font-mono)',
            }}
          >
            Stage: {activeEvent.stage_name || 'triangulation'}
          </span>
        )}
      </div>

      <div className="grid-2col" style={{ alignItems: 'start' }}>
        {/* Canvas Visualizer Column */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
          <div className="canvas-wrapper">
            <canvas ref={canvasRef} width={420} height={420} />
          </div>

          {/* Details & Metrics bar */}
          {activeEvent ? (
            <div
              style={{
                background: 'var(--bg-main)',
                padding: '1rem',
                borderRadius: 'var(--radius-md)',
                border: '1px solid var(--border-color)',
                display: 'flex',
                flexDirection: 'column',
                gap: '0.75rem',
              }}
            >
              {/* Confidence score */}
              <div>
                <div
                  style={{
                    display: 'flex',
                    justifyContent: 'space-between',
                    fontSize: '0.75rem',
                    color: 'var(--text-secondary)',
                    marginBottom: '0.35rem',
                  }}
                >
                  <span style={{ display: 'flex', alignItems: 'center', gap: '0.35rem' }}>
                    <Activity size={13} style={{ color: confidenceColor }} />
                    Triangulation Confidence
                  </span>
                  <span style={{ fontWeight: 700, color: confidenceColor, fontFamily: 'var(--font-mono)' }}>
                    {confidencePercent}%
                  </span>
                </div>
                <div
                  style={{
                    height: 6,
                    width: '100%',
                    background: 'var(--bg-card)',
                    borderRadius: 3,
                    overflow: 'hidden',
                  }}
                >
                  <div
                    style={{
                      height: '100%',
                      width: `${confidencePercent}%`,
                      background: confidenceColor,
                      transition: 'width 0.3s ease',
                    }}
                  />
                </div>
              </div>

              {/* 3D and 2D Point summary */}
              <div
                style={{
                  display: 'grid',
                  gridTemplateColumns: '1fr 1fr',
                  gap: '0.75rem',
                  fontSize: '0.75rem',
                  fontFamily: 'var(--font-mono)',
                }}
              >
                <div
                  style={{
                    background: 'var(--bg-card)',
                    padding: '0.6rem',
                    borderRadius: 'var(--radius-sm)',
                    border: '1px solid var(--border-color)',
                  }}
                >
                  <div style={{ color: 'var(--text-muted)', fontSize: '0.7rem', marginBottom: '0.2rem' }}>
                    <Compass size={11} style={{ display: 'inline', marginRight: 4 }} />
                    3D World (x, y, z)
                  </div>
                  <div style={{ color: 'var(--accent-cyan)', fontWeight: 600 }}>
                    {activeEvent.calculated_3d_point
                      ? `${activeEvent.calculated_3d_point.x.toFixed(1)}, ${activeEvent.calculated_3d_point.y.toFixed(1)}${(activeEvent.calculated_3d_point as any).z !== undefined ? `, ${(activeEvent.calculated_3d_point as any).z.toFixed(1)}` : ''}`
                      : 'N/A'}
                  </div>
                </div>

                <div
                  style={{
                    background: 'var(--bg-card)',
                    padding: '0.6rem',
                    borderRadius: 'var(--radius-sm)',
                    border: '1px solid var(--border-color)',
                  }}
                >
                  <div style={{ color: 'var(--text-muted)', fontSize: '0.7rem', marginBottom: '0.2rem' }}>
                    <Target size={11} style={{ display: 'inline', marginRight: 4 }} />
                    2D Board (x, y)
                  </div>
                  <div style={{ color: 'var(--accent-green)', fontWeight: 600 }}>
                    {activeEvent.board_2d_point
                      ? `${activeEvent.board_2d_point.x.toFixed(1)}, ${activeEvent.board_2d_point.y.toFixed(1)}`
                      : 'N/A'}
                  </div>
                </div>
              </div>

              {/* Debug image inspector action */}
              {activeEvent.debug_image_id && onInspectImage && (
                <button
                  className="btn btn-primary"
                  onClick={() => onInspectImage(activeEvent.debug_image_id)}
                  style={{ justifyContent: 'center', width: '100%', marginTop: '0.25rem' }}
                >
                  <Eye size={15} />
                  Inspect Debug Frame ({activeEvent.debug_image_id.slice(0, 8)}...)
                </button>
              )}
            </div>
          ) : (
            <div
              style={{
                background: 'var(--bg-main)',
                padding: '1.5rem',
                borderRadius: 'var(--radius-md)',
                textAlign: 'center',
                color: 'var(--text-muted)',
                fontSize: '0.85rem',
              }}
            >
              No CV debug events streamed yet.
            </div>
          )}
        </div>

        {/* Debug Event Stream History Feed Column */}
        <div>
          <div
            style={{
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              marginBottom: '0.75rem',
            }}
          >
            <span style={{ fontSize: '0.85rem', fontWeight: 600, color: 'var(--text-secondary)' }}>
              Recent Debug Stream Events ({events.length})
            </span>
          </div>

          <div
            style={{
              display: 'flex',
              flexDirection: 'column',
              gap: '0.5rem',
              maxHeight: '480px',
              overflowY: 'auto',
              paddingRight: '0.25rem',
            }}
          >
            {events.length === 0 ? (
              <div
                style={{
                  padding: '2rem',
                  textAlign: 'center',
                  color: 'var(--text-muted)',
                  fontSize: '0.8rem',
                  border: '1px dashed var(--border-color)',
                  borderRadius: 'var(--radius-md)',
                }}
              >
                Waiting for stream events from gRPC backend...
              </div>
            ) : (
              events
                .slice()
                .reverse()
                .map((ev, i) => {
                  const isSelected = activeEvent?.event_id === ev.event_id;
                  const timeStr = new Date(Number(ev.timestamp_ms)).toLocaleTimeString();

                  return (
                    <div
                      key={ev.event_id || i}
                      onClick={() => onSelectEvent(ev)}
                      style={{
                        padding: '0.75rem',
                        borderRadius: 'var(--radius-sm)',
                        background: isSelected ? 'rgba(0, 242, 254, 0.1)' : 'var(--bg-main)',
                        border: `1px solid ${isSelected ? 'var(--accent-cyan)' : 'var(--border-color)'}`,
                        cursor: 'pointer',
                        transition: 'all 0.15s ease',
                      }}
                    >
                      <div
                        style={{
                          display: 'flex',
                          justifyContent: 'space-between',
                          alignItems: 'center',
                          marginBottom: '0.35rem',
                        }}
                      >
                        <span
                          style={{
                            fontSize: '0.75rem',
                            fontWeight: 700,
                            color: 'var(--accent-cyan)',
                            fontFamily: 'var(--font-mono)',
                          }}
                        >
                          {ev.stage_name || 'triangulation'}
                        </span>
                        <span
                          style={{
                            fontSize: '0.7rem',
                            color: 'var(--text-muted)',
                            fontFamily: 'var(--font-mono)',
                          }}
                        >
                          {timeStr}
                        </span>
                      </div>

                      <div
                        style={{
                          display: 'flex',
                          gap: '0.75rem',
                          fontSize: '0.75rem',
                          color: 'var(--text-secondary)',
                          fontFamily: 'var(--font-mono)',
                        }}
                      >
                        <span>
                          Rays: <strong style={{ color: 'var(--text-primary)' }}>{ev.camera_rays.length}</strong>
                        </span>
                        <span>
                          Conf:{' '}
                          <strong style={{ color: ev.confidence > 0.7 ? 'var(--accent-green)' : 'var(--accent-amber)' }}>
                            {Math.round(ev.confidence * 100)}%
                          </strong>
                        </span>
                        {ev.debug_image_id && (
                          <span style={{ color: 'var(--accent-blue)', display: 'inline-flex', alignItems: 'center', gap: 2 }}>
                            <Eye size={11} /> Frame
                          </span>
                        )}
                      </div>
                    </div>
                  );
                })
            )}
          </div>
        </div>
      </div>
    </div>
  );
};
