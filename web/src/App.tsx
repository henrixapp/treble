import React, { useState, useEffect } from 'react';
import { Header } from './components/Header';
import { ScoreboardView } from './views/ScoreboardView';
import { CalibrationView } from './views/CalibrationView';
import { CamerasView } from './views/CamerasView';
import { SingleDartScore } from './types/service';
import { trebleClient } from './client';

export const App: React.FC = () => {
  const [activeTab, setActiveTab] = useState<'scoreboard' | 'calibration' | 'cameras'>('scoreboard');
  const [isOnline, setIsOnline] = useState<boolean>(false);
  const [scores, setScores] = useState<SingleDartScore[]>([]);

  useEffect(() => {
    // Subscribe to gRPC live score stream
    const unsubscribe = trebleClient.streamScores(
      (newScore) => {
        setScores((prev) => [...prev, newScore]);
      },
      (connected) => {
        setIsOnline(connected);
      }
    );

    return () => unsubscribe();
  }, []);

  return (
    <div className="app-container">
      <Header activeTab={activeTab} setActiveTab={setActiveTab} isOnline={isOnline} />

      <main className="main-content">
        {activeTab === 'scoreboard' && (
          <ScoreboardView scores={scores} onClearScores={() => setScores([])} />
        )}
        {activeTab === 'calibration' && <CalibrationView />}
        {activeTab === 'cameras' && <CamerasView />}
      </main>
    </div>
  );
};

export default App;
