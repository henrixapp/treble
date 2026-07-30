<script setup lang="ts">
import { ref, watch, onMounted } from 'vue';
import { SingleDartScore } from '../types/service';

const props = withDefaults(
  defineProps<{
    scores: SingleDartScore[];
    width?: number;
    height?: number;
  }>(),
  {
    width: 500,
    height: 500,
  }
);

const canvasRef = ref<HTMLCanvasElement | null>(null);
const SECTOR_NUMBERS = [20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5];

function renderBoard() {
  const canvas = canvasRef.value;
  if (!canvas) return;
  const ctx = canvas.getContext('2d');
  if (!ctx) return;

  const width = props.width;
  const height = props.height;
  const size = Math.min(width, height);
  const center = size / 2;
  const radius = size * 0.42;

  ctx.clearRect(0, 0, width, height);

  // Outer board background
  ctx.beginPath();
  ctx.arc(center, center, radius * 1.15, 0, Math.PI * 2);
  ctx.fillStyle = '#0F1319';
  ctx.fill();
  ctx.lineWidth = 4;
  ctx.strokeStyle = '#262E3E';
  ctx.stroke();


  const rBull = radius * 12.7 / 340.0;
  const rOuterBull = radius * 31.8 / 340.0;
  const rTrebleIn = radius * (10.7 / 17.0 - 0.8 / 17.0);
  const rTrebleOut = radius * (10.7 / 17.0);
  const rDoubleIn = radius * (1.0 - 0.8 / 17.0);
  const rDoubleOut = radius * 1.0;

  const angleStep = (Math.PI * 2) / 20;

  for (let i = 0; i < 20; i++) {
    const startAngle = i * angleStep - Math.PI / 2 - angleStep / 2;
    const endAngle = startAngle + angleStep;
    const isEven = i % 2 === 0;

    const colorSingle = isEven ? '#111622' : '#F9FAFB';
    const colorDoubleTreble = isEven ? '#EF4444' : '#10B981';

    // Outer Single
    ctx.beginPath();
    ctx.arc(center, center, rDoubleIn, startAngle, endAngle);
    ctx.arc(center, center, rTrebleOut, endAngle, startAngle, true);
    ctx.fillStyle = colorSingle;
    ctx.fill();
    ctx.strokeStyle = '#374151';
    ctx.lineWidth = 1;
    ctx.stroke();

    // Inner Single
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

  // Plot Dart Hits
  props.scores.forEach((score, idx) => {
    const scale = radius;
    const hitX = center + (score.coords?.x ?? 0) * scale;
    const hitY = center - (score.coords?.y ?? 0) * scale;

    const recencyIndex = props.scores.length - 1 - idx;

    let fillColor = '#94A3B8';
    let strokeColor = '#FFFFFF';
    let radiusSize = 5.5;
    let ringRadius = 0;
    let ringColor = '';

    if (recencyIndex === 0) {
      fillColor = '#00F2FE';
      strokeColor = '#FFFFFF';
      radiusSize = 8;
      ringRadius = 14;
      ringColor = '#00F2FE';
    } else if (recencyIndex === 1) {
      fillColor = '#A855F7';
      strokeColor = '#FFFFFF';
      radiusSize = 6.5;
      ringRadius = 11;
      ringColor = '#A855F7';
    } else if (recencyIndex === 2) {
      fillColor = '#F59E0B';
      strokeColor = '#FFFFFF';
      radiusSize = 6.5;
      ringRadius = 11;
      ringColor = '#F59E0B';
    }

    ctx.beginPath();
    ctx.arc(hitX, hitY, radiusSize, 0, Math.PI * 2);
    ctx.fillStyle = fillColor;
    ctx.fill();
    ctx.lineWidth = 2;
    ctx.strokeStyle = strokeColor;
    ctx.stroke();

    if (ringRadius > 0) {
      ctx.beginPath();
      ctx.arc(hitX, hitY, ringRadius, 0, Math.PI * 2);
      ctx.strokeStyle = ringColor;
      ctx.lineWidth = 2;
      ctx.stroke();
    }
  });
}

onMounted(() => {
  renderBoard();
});

watch(
  () => [props.scores, props.width, props.height],
  () => {
    renderBoard();
  },
  { deep: true }
);
</script>

<template>
  <div class="flex justify-center items-center bg-black rounded-xl overflow-hidden border border-slate-800 relative">
    <canvas ref="canvasRef" :width="width" :height="height" class="max-w-full h-auto block" />
  </div>
</template>
