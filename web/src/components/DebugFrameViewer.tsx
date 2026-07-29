import React, { useEffect } from 'react';
import { useDebugImage } from '../hooks/useDebugImage';
import { X, Image as ImageIcon, Download, RefreshCw, AlertCircle, Maximize2 } from 'lucide-react';

interface DebugFrameViewerProps {
  imageId: string | null;
  onClose: () => void;
  title?: string;
}

export const DebugFrameViewer: React.FC<DebugFrameViewerProps> = ({ imageId, onClose, title }) => {
  const { imageUrl, loading, error } = useDebugImage(imageId);

  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        onClose();
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [onClose]);

  if (!imageId) return null;

  const handleDownload = () => {
    if (!imageUrl) return;
    const a = document.createElement('a');
    a.href = imageUrl;
    a.download = `debug_frame_${imageId}.jpg`;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
  };

  return (
    <div
      style={{
        position: 'fixed',
        inset: 0,
        backgroundColor: 'rgba(0, 0, 0, 0.85)',
        backdropFilter: 'blur(8px)',
        zIndex: 1000,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '1.5rem',
      }}
      onClick={onClose}
    >
      <div
        style={{
          background: 'var(--bg-card)',
          border: '1px solid var(--border-color)',
          borderRadius: 'var(--radius-lg)',
          maxWidth: '900px',
          width: '100%',
          maxHeight: '90vh',
          display: 'flex',
          flexDirection: 'column',
          boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.7)',
          overflow: 'hidden',
        }}
        onClick={(e) => e.stopPropagation()}
      >
        {/* Modal Header */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '1rem 1.25rem',
            borderBottom: '1px solid var(--border-color)',
            background: 'rgba(11, 14, 20, 0.5)',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.6rem' }}>
            <ImageIcon size={20} style={{ color: 'var(--accent-cyan)' }} />
            <div>
              <h3 style={{ fontSize: '1rem', fontWeight: 700, color: 'var(--text-primary)' }}>
                {title || 'CV Debug Frame Inspection'}
              </h3>
              <span
                style={{
                  fontSize: '0.75rem',
                  fontFamily: 'var(--font-mono)',
                  color: 'var(--text-muted)',
                }}
              >
                ID: {imageId}
              </span>
            </div>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            {imageUrl && (
              <button
                className="btn btn-secondary"
                onClick={handleDownload}
                title="Download Debug Frame"
                style={{ padding: '0.4rem 0.75rem' }}
              >
                <Download size={15} />
                Download
              </button>
            )}
            <button
              onClick={onClose}
              style={{
                background: 'transparent',
                border: 'none',
                color: 'var(--text-secondary)',
                cursor: 'pointer',
                padding: '0.4rem',
                borderRadius: '6px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <X size={20} />
            </button>
          </div>
        </div>

        {/* Modal Body / Image View */}
        <div
          style={{
            padding: '1.5rem',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            minHeight: '350px',
            backgroundColor: '#000',
            position: 'relative',
            overflow: 'auto',
          }}
        >
          {loading && (
            <div
              style={{
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                gap: '0.75rem',
                color: 'var(--accent-cyan)',
              }}
            >
              <RefreshCw size={32} className="spin-icon" />
              <span style={{ fontSize: '0.85rem', fontFamily: 'var(--font-mono)' }}>
                Fetching debug image payload via gRPC...
              </span>
            </div>
          )}

          {error && !loading && (
            <div
              style={{
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                gap: '0.75rem',
                color: 'var(--accent-red)',
                textAlign: 'center',
                padding: '2rem',
              }}
            >
              <AlertCircle size={36} />
              <div>
                <h4 style={{ fontSize: '0.95rem', fontWeight: 600, marginBottom: '0.25rem' }}>
                  Image Fetch Error
                </h4>
                <p style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>{error}</p>
              </div>
            </div>
          )}

          {imageUrl && !loading && (
            <img
              src={imageUrl}
              alt={`Debug Frame ${imageId}`}
              style={{
                maxWidth: '100%',
                maxHeight: '70vh',
                objectFit: 'contain',
                borderRadius: 'var(--radius-sm)',
                boxShadow: '0 4px 20px rgba(0, 0, 0, 0.5)',
              }}
            />
          )}
        </div>
      </div>
    </div>
  );
};
