import React from 'react';
import { SystemStatus, SystemStatus_State } from '../proto/service';
import { useStreamSystemStatus } from '../hooks/useStreamSystemStatus';
import { Activity, Camera, AlertTriangle, CheckCircle, RefreshCw } from 'lucide-react';

interface SystemStatusBadgeProps {
  status?: SystemStatus | null;
  connected?: boolean;
  systemFps?: number;
}

const STATE_CONFIG: Record<
  SystemStatus_State,
  { label: string; bg: string; color: string; border: string; animate?: boolean }
> = {
  [SystemStatus_State.UNINITIALIZED]: {
    label: 'UNINITIALIZED',
    bg: 'rgba(107, 114, 128, 0.2)',
    color: '#9CA3AF',
    border: 'rgba(107, 114, 128, 0.4)',
  },
  [SystemStatus_State.IDLE]: {
    label: 'ENGINE IDLE',
    bg: 'rgba(16, 185, 129, 0.15)',
    color: '#10B981',
    border: 'rgba(16, 185, 129, 0.3)',
  },
  [SystemStatus_State.MOTION_DETECTED]: {
    label: 'MOTION DETECTED',
    bg: 'rgba(0, 242, 254, 0.2)',
    color: '#00F2FE',
    border: 'rgba(0, 242, 254, 0.5)',
    animate: true,
  },
  [SystemStatus_State.PROCESSING_DART]: {
    label: 'PROCESSING DART',
    bg: 'rgba(245, 158, 11, 0.2)',
    color: '#F59E0B',
    border: 'rgba(245, 158, 11, 0.5)',
    animate: true,
  },
  [SystemStatus_State.CALIBRATING]: {
    label: 'CALIBRATING',
    bg: 'rgba(168, 85, 247, 0.2)',
    color: '#C084FC',
    border: 'rgba(168, 85, 247, 0.5)',
    animate: true,
  },
  [SystemStatus_State.ERROR]: {
    label: 'ENGINE ERROR',
    bg: 'rgba(239, 68, 68, 0.2)',
    color: '#EF4444',
    border: 'rgba(239, 68, 68, 0.5)',
  },
};

export const SystemStatusBadge: React.FC<SystemStatusBadgeProps> = (props) => {
  const hookResult = useStreamSystemStatus();

  const status = props.status !== undefined ? props.status : hookResult.status;
  const connected = props.connected !== undefined ? props.connected : hookResult.connected;
  const systemFps = props.systemFps !== undefined ? props.systemFps : hookResult.systemFps;

  const stateEnum = status?.state ?? SystemStatus_State.UNINITIALIZED;
  const stateCfg = STATE_CONFIG[stateEnum] || STATE_CONFIG[SystemStatus_State.UNINITIALIZED];

  return (
    <div className="system-status-container" style={{ display: 'flex', alignItems: 'center', gap: '0.75rem', flexWrap: 'wrap' }}>
      {/* State Badge */}
      <div
        className={`status-pill ${stateCfg.animate ? 'pulse' : ''}`}
        style={{
          display: 'inline-flex',
          alignItems: 'center',
          gap: '0.4rem',
          padding: '0.35rem 0.75rem',
          borderRadius: '9999px',
          fontSize: '0.75rem',
          fontWeight: 700,
          letterSpacing: '0.04em',
          background: stateCfg.bg,
          color: stateCfg.color,
          border: `1px solid ${stateCfg.border}`,
          textTransform: 'uppercase',
        }}
      >
        {stateEnum === SystemStatus_State.ERROR ? (
          <AlertTriangle size={13} />
        ) : stateCfg.animate ? (
          <RefreshCw size={13} className="spin-icon" />
        ) : (
          <CheckCircle size={13} />
        )}
        {stateCfg.label}
      </div>

      {/* System FPS */}
      <div
        style={{
          display: 'inline-flex',
          alignItems: 'center',
          gap: '0.35rem',
          padding: '0.35rem 0.65rem',
          borderRadius: '8px',
          background: 'rgba(38, 46, 62, 0.6)',
          border: '1px solid var(--border-color)',
          fontSize: '0.75rem',
          fontFamily: 'var(--font-mono)',
          color: 'var(--text-secondary)',
        }}
      >
        <Activity size={13} style={{ color: 'var(--accent-cyan)' }} />
        <span>{systemFps > 0 ? systemFps.toFixed(1) : '0.0'} FPS</span>
      </div>

      {/* Cameras Status Badges */}
      {status?.camera_statuses && status.camera_statuses.length > 0 && (
        <div style={{ display: 'flex', gap: '0.4rem', alignItems: 'center' }}>
          {status.camera_statuses.map((cam) => (
            <div
              key={cam.cam_id}
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '0.3rem',
                padding: '0.25rem 0.5rem',
                borderRadius: '6px',
                background: cam.connected ? 'rgba(16, 185, 129, 0.1)' : 'rgba(239, 68, 68, 0.1)',
                border: `1px solid ${cam.connected ? 'rgba(16, 185, 129, 0.3)' : 'rgba(239, 68, 68, 0.3)'}`,
                fontSize: '0.7rem',
                fontFamily: 'var(--font-mono)',
                color: cam.connected ? 'var(--accent-green)' : 'var(--accent-red)',
              }}
              title={cam.connected ? `Cam ${cam.cam_id}: ${cam.fps.toFixed(1)} FPS, ${cam.dropped_frames} dropped` : `Cam ${cam.cam_id}: Disconnected`}
            >
              <Camera size={11} />
              <span>C{cam.cam_id}: {cam.connected ? `${cam.fps.toFixed(0)}fps` : 'OFF'}</span>
            </div>
          ))}
        </div>
      )}

      {/* Stream Connection Indicator */}
      <div
        style={{
          display: 'inline-flex',
          alignItems: 'center',
          gap: '0.4rem',
          padding: '0.3rem 0.65rem',
          borderRadius: '9999px',
          fontSize: '0.75rem',
          fontWeight: 600,
          border: '1px solid var(--border-color)',
          background: 'var(--bg-main)',
          color: connected ? 'var(--accent-green)' : 'var(--text-muted)',
        }}
      >
        <span
          style={{
            width: 7,
            height: 7,
            borderRadius: '50%',
            backgroundColor: connected ? 'var(--accent-green)' : 'var(--accent-red)',
            boxShadow: connected ? '0 0 8px var(--accent-green)' : 'none',
          }}
        />
        {connected ? 'Live' : 'Connecting'}
      </div>
    </div>
  );
};
