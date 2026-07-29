import React from 'react';
import { DartboardCanvas } from '../components/DartboardCanvas';
import { ScoreHistory } from '../components/ScoreHistory';
import { SingleDartScore } from '../types/service';

interface ScoreboardViewProps {
  scores: SingleDartScore[];
  onClearScores: () => void;
}

export const ScoreboardView: React.FC<ScoreboardViewProps> = ({ scores, onClearScores }) => {
  const latestScore = scores.length > 0 ? scores[scores.length - 1] : null;

  return (
    <div className="grid-2col">
      <div className="card" style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div className="card-header" style={{ width: '100%' }}>
          <h3 className="card-title">Live 2D Dartboard Visualizer</h3>
          {latestScore && (
            <span style={{ fontSize: '0.9rem', color: 'var(--accent-cyan)', fontWeight: 700 }}>
              Last Hit: ({latestScore.coords?.x.toFixed(1) ?? '0.0'}, {latestScore.coords?.y.toFixed(1) ?? '0.0'})
            </span>
          )}
        </div>

        <DartboardCanvas scores={scores} width={460} height={460} />
      </div>

      <ScoreHistory scores={scores} onClear={onClearScores} />
    </div>
  );
};
