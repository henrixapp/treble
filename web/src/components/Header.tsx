import React from 'react';
import { Target, Crosshair, Camera, Activity, Layers } from 'lucide-react';
import { SystemStatusBadge } from './SystemStatusBadge';
import { SystemStatus } from '../proto/service';

export type TabType = 'scoreboard' | 'calibration' | 'cameras' | 'debug';

interface HeaderProps {
  activeTab: TabType;
  setActiveTab: (tab: TabType) => void;
  isOnline: boolean;
  systemStatus?: SystemStatus | null;
  systemFps?: number;
}

export const Header: React.FC<HeaderProps> = ({
  activeTab,
  setActiveTab,
  isOnline,
  systemStatus,
  systemFps,
}) => {
  return (
    <header className="app-header">
      <div className="logo-group">
        <Target className="logo-icon" />
        <span className="logo-title">TREBLE</span>
      </div>

      <nav className="nav-tabs">
        <button
          className={`nav-button ${activeTab === 'scoreboard' ? 'active' : ''}`}
          onClick={() => setActiveTab('scoreboard')}
        >
          <Activity size={16} />
          Scoreboard
        </button>
        <button
          className={`nav-button ${activeTab === 'calibration' ? 'active' : ''}`}
          onClick={() => setActiveTab('calibration')}
        >
          <Crosshair size={16} />
          Calibration
        </button>
        <button
          className={`nav-button ${activeTab === 'cameras' ? 'active' : ''}`}
          onClick={() => setActiveTab('cameras')}
        >
          <Camera size={16} />
          Cameras
        </button>
        <button
          className={`nav-button ${activeTab === 'debug' ? 'active' : ''}`}
          onClick={() => setActiveTab('debug')}
        >
          <Layers size={16} />
          CV Debug
        </button>
      </nav>

      <SystemStatusBadge status={systemStatus} connected={isOnline} systemFps={systemFps} />
    </header>
  );
};
