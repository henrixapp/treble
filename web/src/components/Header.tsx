import React from 'react';
import { Target, Crosshair, Camera, Activity } from 'lucide-react';

interface HeaderProps {
  activeTab: 'scoreboard' | 'calibration' | 'cameras';
  setActiveTab: (tab: 'scoreboard' | 'calibration' | 'cameras') => void;
  isOnline: boolean;
}

export const Header: React.FC<HeaderProps> = ({ activeTab, setActiveTab, isOnline }) => {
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
      </nav>

      <div className={`status-badge ${isOnline ? 'status-online' : 'status-offline'}`}>
        <span className="status-dot"></span>
        {isOnline ? 'gRPC Online' : 'Connecting...'}
      </div>
    </header>
  );
};
