import React, { useState, useEffect } from 'react';
import { trebleClient } from '../client';
import { Camera, RefreshCw } from 'lucide-react';

export const CameraGrid: React.FC = () => {
  const [camIds] = useState<number[]>([0, 2, 4, 6]);
  const [images, setImages] = useState<Record<number, string>>({});
  const [loading, setLoading] = useState<boolean>(false);

  const fetchCameraImages = async () => {
    setLoading(true);
    const newImages: Record<number, string> = {};

    for (const id of camIds) {
      const res = await trebleClient.getCameraPicture(id);
      if (res.image && res.image.data && res.image.data.length > 0) {
        const dataStr =
          typeof res.image.data === 'string'
            ? res.image.data
            : btoa(String.fromCharCode.apply(null, Array.from(res.image.data)));
        newImages[id] = `data:image/${res.image.encoding};base64,${dataStr}`;
      }
    }

    setImages(newImages);
    setLoading(false);
  };

  useEffect(() => {
    fetchCameraImages();
    const interval = setInterval(fetchCameraImages, 3000);
    return () => clearInterval(interval);
  }, []);

  return (
    <div className="card">
      <div className="card-header">
        <h3 className="card-title">
          <Camera className="icon" size={20} />
          Multi-Camera Grid & Diagnostic Feed
        </h3>
        <button className="btn btn-secondary" onClick={fetchCameraImages} disabled={loading}>
          <RefreshCw size={16} className={loading ? 'spin' : ''} />
          Refresh Feeds
        </button>
      </div>

      <div className="grid-2col">
        {camIds.map((id) => (
          <div
            key={id}
            style={{
              background: 'var(--bg-main)',
              borderRadius: 'var(--radius-md)',
              padding: '1rem',
              border: '1px solid var(--border-color)',
            }}
          >
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                marginBottom: '0.75rem',
                fontSize: '0.9rem',
                fontWeight: 600,
              }}
            >
              <span>Camera ID: {id} (/dev/video{id})</span>
              <span style={{ color: images[id] ? 'var(--accent-green)' : 'var(--text-muted)' }}>
                {images[id] ? 'ACTIVE' : 'NO FRAME'}
              </span>
            </div>

            <div className="canvas-wrapper" style={{ height: '260px' }}>
              {images[id] ? (
                <img
                  src={images[id]}
                  alt={`Camera ${id}`}
                  style={{ width: '100%', height: '100%', objectFit: 'contain' }}
                />
              ) : (
                <div style={{ color: 'var(--text-muted)', fontSize: '0.85rem' }}>
                  Camera {id} frame unavailable
                </div>
              )}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};
