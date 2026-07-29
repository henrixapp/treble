import React, { useState, useEffect, useRef } from 'react';
import { CameraConfig, Corner, CORNER_NAMES, BoardConfig } from '../types/service';
import { trebleClient } from '../client';
import { Save, RefreshCw, Crosshair } from 'lucide-react';

export const CameraCalibrator: React.FC = () => {
  const [selectedCam, setSelectedCam] = useState<number>(0);
  const [corners, setCorners] = useState<Corner[]>([]);
  const [activeCorner, setActiveCorner] = useState<string>(CORNER_NAMES[0]);
  const [imageSrc, setImageSrc] = useState<string | null>(null);
  const [saving, setSaving] = useState<boolean>(false);
  const [message, setMessage] = useState<string | null>(null);
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  // Load camera config & image frame
  useEffect(() => {
    loadCameraData(selectedCam);
  }, [selectedCam]);

  const loadCameraData = async (camId: number) => {
    // 1. Fetch Board Config
    const config = await trebleClient.getBoardConfig();
    const camCfg = config.camera_configs.find((c) => c.cam_id === camId);
    if (camCfg && camCfg.corners.length > 0) {
      setCorners(camCfg.corners);
    } else {
      // Default empty corners
      setCorners(CORNER_NAMES.map((name) => ({ name, image_coord: { x: 320, y: 240 } })));
    }

    // 2. Fetch Camera Image
    const imgData = await trebleClient.getCameraPicture(camId);
    if (imgData.image && imgData.image.data && imgData.image.data.length > 0) {
      const dataStr =
        typeof imgData.image.data === 'string'
          ? imgData.image.data
          : btoa(String.fromCharCode.apply(null, Array.from(imgData.image.data)));
      setImageSrc(`data:image/${imgData.image.encoding};base64,${dataStr}`);
    } else {
      setImageSrc(null);
    }
  };

  // Draw camera frame & corner markers on canvas
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    ctx.clearRect(0, 0, canvas.width, canvas.height);

    if (imageSrc) {
      const img = new Image();
      img.src = imageSrc;
      img.onload = () => {
        ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
        drawMarkers(ctx);
      };
    } else {
      // Background grid placeholder
      ctx.fillStyle = '#0F1319';
      ctx.fillRect(0, 0, canvas.width, canvas.height);

      ctx.strokeStyle = '#262E3E';
      ctx.lineWidth = 1;
      for (let x = 0; x < canvas.width; x += 40) {
        ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, canvas.height); ctx.stroke();
      }
      for (let y = 0; y < canvas.height; y += 40) {
        ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(canvas.width, y); ctx.stroke();
      }

      ctx.fillStyle = '#6B7280';
      ctx.font = '14px Inter, sans-serif';
      ctx.fillText(`Camera ${selectedCam} Feed (Click canvas to position marker)`, 20, 30);
      drawMarkers(ctx);
    }
  }, [imageSrc, corners, activeCorner]);

  const drawMarkers = (ctx: CanvasRenderingContext2D) => {
    corners.forEach((c) => {
      const isActive = c.name === activeCorner;
      const x = c.image_coord?.x ?? 0;
      const y = c.image_coord?.y ?? 0;

      ctx.beginPath();
      ctx.arc(x, y, isActive ? 8 : 5, 0, Math.PI * 2);
      ctx.fillStyle = isActive ? '#00F2FE' : '#10B981';
      ctx.fill();
      ctx.lineWidth = 2;
      ctx.strokeStyle = '#FFFFFF';
      ctx.stroke();

      if (isActive) {
        ctx.beginPath();
        ctx.arc(x, y, 14, 0, Math.PI * 2);
        ctx.strokeStyle = '#00F2FE';
        ctx.lineWidth = 2;
        ctx.stroke();
      }

      ctx.fillStyle = '#FFFFFF';
      ctx.font = '10px JetBrains Mono';
      ctx.fillText(c.name.replace('outside', ''), x + 10, y + 4);
    });
  };

  const handleCanvasClick = (e: React.MouseEvent<HTMLCanvasElement>) => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const rect = canvas.getBoundingClientRect();
    const x = Math.round(e.clientX - rect.left);
    const y = Math.round(e.clientY - rect.top);

    // Update coordinate of active corner
    setCorners((prev) =>
      prev.map((c) => (c.name === activeCorner ? { ...c, image_coord: { x, y } } : c))
    );

    // Move to next corner automatically
    const idx = CORNER_NAMES.indexOf(activeCorner as any);
    if (idx >= 0 && idx < CORNER_NAMES.length - 1) {
      setActiveCorner(CORNER_NAMES[idx + 1]);
    }
  };

  const handleSave = async () => {
    setSaving(true);
    setMessage(null);

    const config: BoardConfig = {
      camera_configs: [
        {
          cam_id: selectedCam,
          corners: corners,
        },
      ],
    };

    const res = await trebleClient.setBoardConfig(config);
    setSaving(false);
    setMessage(res.status_text || 'Configuration updated successfully!');
  };

  return (
    <div className="grid-2col">
      <div className="card">
        <div className="card-header">
          <h3 className="card-title">
            <Crosshair className="icon" size={20} />
            Camera Alignment Feed (Cam {selectedCam})
          </h3>
          <div style={{ display: 'flex', gap: '0.5rem' }}>
            <select
              className="btn btn-secondary"
              value={selectedCam}
              onChange={(e) => setSelectedCam(Number(e.target.value))}
            >
              <option value={0}>Camera 0</option>
              <option value={2}>Camera 2</option>
              <option value={4}>Camera 4</option>
              <option value={6}>Camera 6</option>
            </select>
            <button className="btn btn-secondary" onClick={() => loadCameraData(selectedCam)}>
              <RefreshCw size={16} />
            </button>
          </div>
        </div>

        <div className="canvas-wrapper">
          <canvas
            ref={canvasRef}
            width={640}
            height={480}
            onClick={handleCanvasClick}
            style={{ cursor: 'crosshair' }}
          />
        </div>
      </div>

      <div className="card">
        <div className="card-header">
          <h3 className="card-title">Corner Point Markers</h3>
          <button className="btn btn-primary" onClick={handleSave} disabled={saving}>
            <Save size={16} />
            {saving ? 'Saving...' : 'Save Calibration'}
          </button>
        </div>

        {message && (
          <div
            style={{
              padding: '0.75rem',
              borderRadius: 'var(--radius-sm)',
              background: 'rgba(16, 185, 129, 0.15)',
              color: 'var(--accent-green)',
              marginBottom: '1rem',
              fontSize: '0.875rem',
            }}
          >
            {message}
          </div>
        )}

        <p style={{ color: 'var(--text-muted)', fontSize: '0.85rem', marginBottom: '1rem' }}>
          Select a corner reference point below and click its position on the camera image canvas.
        </p>

        <div
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(2, 1fr)',
            gap: '0.5rem',
            maxHeight: '380px',
            overflowY: 'auto',
          }}
        >
          {corners.map((c) => {
            const isActive = c.name === activeCorner;
            return (
              <div
                key={c.name}
                onClick={() => setActiveCorner(c.name)}
                style={{
                  padding: '0.6rem 0.8rem',
                  borderRadius: 'var(--radius-sm)',
                  background: isActive ? 'rgba(0, 242, 254, 0.15)' : 'var(--bg-main)',
                  border: isActive ? '1px solid var(--accent-cyan)' : '1px solid var(--border-color)',
                  cursor: 'pointer',
                  fontSize: '0.8rem',
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',

                }}
              >
                <span style={{ fontWeight: isActive ? 700 : 500 }}>{c.name}</span>
                <span style={{ fontFamily: 'var(--font-mono)', color: 'var(--accent-cyan)' }}>
                  ({c.image_coord?.x ?? 0}, {c.image_coord?.y ?? 0})
                </span>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
};
