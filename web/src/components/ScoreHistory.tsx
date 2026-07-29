import React from 'react';
import { SingleDartScore, Multiplicity, Field } from '../types/service';

interface ScoreHistoryProps {
  scores: SingleDartScore[];
  onClear?: () => void;
}

export const ScoreHistory: React.FC<ScoreHistoryProps> = ({ scores, onClear }) => {
  const getMultiplicityBadge = (multi: Multiplicity) => {
    switch (multi) {
      case Multiplicity.SINGLE:
        return <span className="badge-multi multi-single">SINGLE (1x)</span>;
      case Multiplicity.DOUBLE:
        return <span className="badge-multi multi-double">DOUBLE (2x)</span>;
      case Multiplicity.TREBLE:
        return <span className="badge-multi multi-treble">TREBLE (3x)</span>;
      case Multiplicity.MISS:
      default:
        return <span className="badge-multi multi-miss">MISS (0x)</span>;
    }
  };

  const getPoints = (score: SingleDartScore): number => {
    if (score.multiplicity === Multiplicity.MISS) return 0;
    const sectionVal = score.section === Field.SINGLEBULL ? 25 : score.section;
    const multVal =
      score.multiplicity === Multiplicity.SINGLE
        ? 1
        : score.multiplicity === Multiplicity.DOUBLE
        ? 2
        : score.multiplicity === Multiplicity.TREBLE
        ? 3
        : 0;
    return sectionVal * multVal;
  };

  return (
    <div className="card">
      <div className="card-header">
        <h3 className="card-title">Live Score Stream</h3>
        {onClear && scores.length > 0 && (
          <button className="btn btn-secondary" onClick={onClear}>
            Clear History
          </button>
        )}
      </div>

      {scores.length === 0 ? (
        <p style={{ color: 'var(--text-muted)', textAlign: 'center', padding: '2rem 0' }}>
          Waiting for dart hits... Throw a dart on the board!
        </p>
      ) : (
        <table className="score-table">
          <thead>
            <tr>
              <th>#</th>
              <th>Multiplicity</th>
              <th>Sector</th>
              <th>Points</th>
              <th>Coords (X, Y)</th>
            </tr>
          </thead>
          <tbody>
            {[...scores].reverse().map((score, index) => (
              <tr key={scores.length - index}>
                <td>#{scores.length - index}</td>
                <td>{getMultiplicityBadge(score.multiplicity)}</td>
                <td>{score.section === Field.SINGLEBULL ? 'BULL' : `Field ${score.section}`}</td>
                <td style={{ fontWeight: 700, color: 'var(--accent-cyan)' }}>
                  {getPoints(score)} pts
                </td>
                <td>
                  ({score.coords?.x.toFixed(1) ?? '0.0'}, {score.coords?.y.toFixed(1) ?? '0.0'})
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
};
