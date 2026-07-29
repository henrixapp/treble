import React, { useState, useEffect } from 'react';
import { Header, TabType } from './components/Header';
import { ScoreboardView } from './views/ScoreboardView';
import { CalibrationView } from './views/CalibrationView';
import { CamerasView } from './views/CamerasView';
import { CvPipelineVisualizer } from './components/CvPipelineVisualizer';
import { DebugFrameViewer } from './components/DebugFrameViewer';
import { SingleDartScore, CvDebugEvent } from './types/service';
import { trebleClient } from './client';
import { useStreamSystemStatus } from './hooks/useStreamSystemStatus';
import { useStreamCvDebug } from './hooks/useStreamCvDebug';

export const App: React.FC = () => {
  const [activeTab, setActiveTab] = useState<TabType>('scoreboard');
  const [scores, setScores] = useState<SingleDartScore[]>([]);

  // Custom Hooks for streaming state
  const { status, connected: systemConnected, systemFps } = useStreamSystemStatus();
  const { debugEvents } = useStreamCvDebug();

  const [selectedCvEvent, setSelectedCvEvent] = useState<CvDebugEvent | null>(null);
  const [inspectedImageId, setInspectedImageId] = useState<string | null>(null);

  useEffect(() => {
    // Subscribe to gRPC live score stream
    const unsubscribe = trebleClient.streamScores(
      (newScore) => {
        setScores((prev) => [...prev, newScore]);
      }
    );

    return () => unsubscribe();
  }, []);

  return (
    <div className="app-container">
      <Header
        activeTab={activeTab}
        setActiveTab={setActiveTab}
        isOnline={systemConnected}
        systemStatus={status}
        systemFps={systemFps}
      />

      <main className="main-content">
        {activeTab === 'scoreboard' && (
          <ScoreboardView scores={scores} onClearScores={() => setScores([])} />
        )}
        {activeTab === 'calibration' && <CalibrationView />}
        {activeTab === 'cameras' && <CamerasView />}
        {activeTab === 'debug' && (
          <CvPipelineVisualizer
            events={debugEvents}
            selectedEvent={selectedCvEvent}
            onSelectEvent={setSelectedCvEvent}
            onInspectImage={(imageId: string) => setInspectedImageId(imageId)}
          />
        )}
      </main>

      {/* On-demand Debug Frame Inspection Modal */}
      <DebugFrameViewer
        imageId={inspectedImageId}
        onClose={() => setInspectedImageId(null)}
      />
    </div>
  );
};

export default App;
