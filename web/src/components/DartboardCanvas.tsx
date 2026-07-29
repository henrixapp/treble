import React, { useEffect, useRef } from 'react';
import { SingleDartScore } from '../types/service';

interface DartboardCanvasProps {
  scores: SingleDartScore[];
  width?: number;
  height?: number;
}

const SECTOR_NUMBERS = [20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5];

export const DartboardCanvas: React.FC<DartboardCanvasProps> = ({
  scores,
  width = 500,
  height = 500,
}) => {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const size = Math.min(width, height);
    const center = size / 2;
    const radius = size * 0.42;

    ctx.clearRect(0, 0, width, height);

    // Draw background outer board
    ctx.beginPath();
    ctx.arc(center, center, radius * 1.15, 0, Math.PI * 2);
    ctx.fillStyle = '#0F1319';
    ctx.fill();
    ctx.lineWidth = 4;
    ctx.strokeStyle = '#262E3E';
    ctx.stroke();

    // Sector dimensions (mm ratios mapped to radius)
    const rBull = radius * 0.07;
    const rOuterBull = radius * 0.16;
    const rTrebleIn = radius * 0.58;
    const rTrebleOut = radius * 0.65;
    const rDoubleIn = radius * 0.93;
    const rDoubleOut = radius * 1.0;

    const angleStep = (Math.PI * 2) / 20;

    // Draw 20 Sectors
    for (let i = 0; i < 20; i++) {
      const startAngle = i * angleStep - Math.PI / 2 - angleStep / 2;
      const endAngle = startAngle + angleStep;
      const isEven = i % 2 === 0;

      const colorSingle = isEven ? '#111622' : '#F9FAFB';
      const colorDoubleTreble = isEven ? '#EF4444' : '#10B981';

      // Outer Single Sector
      ctx.beginPath();
      ctx.arc(center, center, rDoubleIn, startAngle, endAngle);
      ctx.arc(center, center, rTrebleOut, endAngle, startAngle, true);
      ctx.fillStyle = colorSingle;
      ctx.fill();
      ctx.strokeStyle = '#374151';
      ctx.lineWidth = 1;
      ctx.stroke();

      // Inner Single Sector
      ctx.beginPath();
      ctx.arc(center, center, rTrebleIn, startAngle, endAngle);
      ctx.arc(center, center, rOuterBull, endAngle, startAngle, true);
      ctx.fillStyle = colorSingle;
      ctx.fill();
      ctx.stroke();

      // Double Ring
      ctx.beginPath();
      ctx.arc(center, center, rDoubleOut, startAngle, endAngle);
      ctx.arc(center, center, rDoubleIn, endAngle, startAngle, true);
      ctx.fillStyle = colorDoubleTreble;
      ctx.fill();
      ctx.stroke();

      // Treble Ring
      ctx.beginPath();
      ctx.arc(center, center, rTrebleOut, startAngle, endAngle);
      ctx.arc(center, center, rTrebleIn, endAngle, startAngle, true);
      ctx.fillStyle = colorDoubleTreble;
      ctx.fill();
      ctx.stroke();

      // Number Labels
      const numAngle = startAngle + angleStep / 2;
      const numRadius = radius * 1.08;
      const numX = center + numRadius * Math.cos(numAngle);
      const numY = center + numRadius * Math.sin(numAngle);

      ctx.fillStyle = '#9CA3AF';
      ctx.font = 'bold 14px Inter, sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText(SECTOR_NUMBERS[i].toString(), numX, numY);
    }

    // Outer Bullseye
    ctx.beginPath();
    ctx.arc(center, center, rOuterBull, 0, Math.PI * 2);
    ctx.fillStyle = '#10B981';
    ctx.fill();
    ctx.stroke();

    // Inner Bullseye
    ctx.beginPath();
    ctx.arc(center, center, rBull, 0, Math.PI * 2);
    ctx.fillStyle = '#EF4444';
    ctx.fill();
    ctx.stroke();

    // Plot Dart Hit Coordinates
    scores.forEach((score, idx) => {
      // Map normalized/mm coordinates to canvas pixel coordinates
      // Assume coordinates centered around (0,0) in mm, radius ~170mm
      const scale = radius / 170.0;
      const hitX = center + (score.coords?.x ?? 0) * scale;
      const hitY = center - (score.coords?.y ?? 0) * scale;

      const isLatest = idx === scores.length - 1;

      ctx.beginPath();
      ctx.arc(hitX, hitY, isLatest ? 8 : 5, 0, Math.PI * 2);
      ctx.fillStyle = isLatest ? '#00F2FE' : '#F59E0B';
      ctx.fill();
      ctx.lineWidth = 2;
      ctx.strokeStyle = '#FFFFFF';
      ctx.stroke();

      if (isLatest) {
        ctx.beginPath();
        ctx.arc(hitX, hitY, 14, 0, Math.PI * 2);
        ctx.strokeStyle = '#00F2FE';
        ctx.lineWidth = 2;
        ctx.stroke();
      }
    });
  }, [scores, width, height]);

  return (
    <div className="canvas-wrapper">
      <canvas ref={canvasRef} width={width} height={height} />
    </div>
  );
};
