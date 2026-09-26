<script setup lang="ts">
import { ref, computed, toRef, watch, onMounted, onUnmounted, defineComponent, h } from 'vue';
import { CvDebugEvent, CameraAnalysisData, DebugImageInfo, Line, NamedLine } from '../proto/service';
import { useDebugImage } from '../composables/useDebugImage';
import {
  X,
  Image as ImageIcon,
  Download,
  RefreshCw,
  AlertCircle,
  Grid,
  Maximize2,
  Camera,
  Layers,
  ChevronLeft,
  ChevronRight,
  Crosshair,
  Grid as WireIcon,
  ZoomIn,
  ZoomOut,
  RotateCcw,
  Hand,
  Check,
  CheckCircle2,
  Target,
  Sliders,
  Eye,
  Award,
  Sparkles,
} from 'lucide-vue-next';

function getStrategyColor(strategyName: string): string {
  const name = strategyName ? strategyName.toLowerCase() : '';
  if (name === 'tip_first') return '#ec4899'; // Pink
  if (name === 'skeleton_pca') return '#06b6d4'; // Cyan
  if (name === 'ransac') return '#84cc16'; // Lime
  if (name === 'baseline_pca' || name === 'pca') return '#f43f5e'; // Rose
  if (name.includes('hough')) return '#eab308'; // Yellow
  if (name.includes('contour')) return '#10b981'; // Emerald
  return '#a855f7'; // Purple fallback
}

function formatStrategyName(name: string): string {
  if (!name) return 'Unknown';
  const lower = name.toLowerCase();
  if (lower === 'tip_first') return 'Tip First';
  if (lower === 'skeleton_pca') return 'Skeleton PCA';
  if (lower === 'ransac') return 'RANSAC';
  if (lower === 'baseline_pca' || lower === 'pca') return 'PCA';
  return name.replace(/_/g, ' ').replace(/\b\w/g, (l) => l.toUpperCase());
}

function isWinningCandidate(cand: NamedLine, dartLine: Line | null): boolean {
  if (!dartLine || !dartLine.a || !dartLine.b || !cand.line || !cand.line.a || !cand.line.b) {
    return false;
  }
  return (
    Math.abs(cand.line.a.x - dartLine.a.x) < 1.5 &&
    Math.abs(cand.line.a.y - dartLine.a.y) < 1.5 &&
    Math.abs(cand.line.b.x - dartLine.b.x) < 1.5 &&
    Math.abs(cand.line.b.y - dartLine.b.y) < 1.5
  );
}

// Internal component for displaying a camera debug frame with Canvas rendering, Pan/Zoom & Magnifier Loupe
const DebugFrameCard = defineComponent({
  name: 'DebugFrameCard',
  props: {
    imageId: { type: String, required: true },
    label: { type: String, default: '' },
    camId: { type: String, default: '' },
    imageType: { type: String, default: '' },
    width: { type: Number, default: 640 },
    height: { type: Number, default: 480 },
    dartLine: { type: Object as () => Line | null, default: null },
    projectedWires: { type: Array as () => Line[], default: () => [] },
    candidateLines: { type: Array as () => NamedLine[], default: () => [] },
    showLineOverlay: { type: Boolean, default: true },
    showWireOverlay: { type: Boolean, default: true },
    showCandidateLines: { type: Boolean, default: true },
    selectedStrategy: { type: String, default: 'all' },
    hoveredStrategy: { type: String as () => string | null, default: null },
    showMagnifier: { type: Boolean, default: false },
    relativeLoupeZoom: { type: Number, default: 3 },
    scale: { type: Number, default: 1 },
    offsetX: { type: Number, default: 0 },
    offsetY: { type: Number, default: 0 },
    panMode: { type: Boolean, default: false },
    isGrid: { type: Boolean, default: false },
    lineDisagreement: { type: Boolean, default: false },
    inlierRatio: { type: Number, default: 0 },
  },
  emits: ['select', 'select-strategy', 'hover-strategy', 'update-view', 'update-mouse-pos'],
  setup(props, { emit }) {
    const imageIdRef = toRef(props, 'imageId');
    const { imageUrl, loading, error } = useDebugImage(imageIdRef);

    const canvasRef = ref<HTMLCanvasElement | null>(null);
    const currentImg = ref<HTMLImageElement | null>(null);

    // Mouse & Pan interaction state
    const mouseViewPos = ref<{ viewX: number; viewY: number } | null>(null);
    const mouseImgPos = ref<{ x: number; y: number } | null>(null);
    const isPanning = ref<boolean>(false);
    const isSpacePressed = ref<boolean>(false);

    let dragStartX = 0;
    let dragStartY = 0;
    let initialOffsetX = 0;
    let initialOffsetY = 0;

    // Load HTML Image whenever imageUrl changes
    watch(
      imageUrl,
      (newUrl) => {
        if (!newUrl) {
          currentImg.value = null;
          renderCanvas();
          return;
        }
        const img = new Image();
        img.onload = () => {
          currentImg.value = img;
          renderCanvas();
        };
        img.onerror = () => {
          currentImg.value = null;
          renderCanvas();
        };
        img.src = newUrl;
      },
      { immediate: true }
    );

    function getCanvasCoordinates(e: MouseEvent): { viewX: number; viewY: number } | null {
      const canvas = canvasRef.value;
      if (!canvas) return null;
      const rect = canvas.getBoundingClientRect();
      if (rect.width === 0 || rect.height === 0) return null;

      const cssX = e.clientX - rect.left;
      const cssY = e.clientY - rect.top;

      const viewX = cssX * (canvas.width / rect.width);
      const viewY = cssY * (canvas.height / rect.height);
      return { viewX, viewY };
    }

    function viewportToImageCoords(viewX: number, viewY: number): { x: number; y: number } {
      const s = props.isGrid ? 1 : props.scale;
      const ox = props.isGrid ? 0 : props.offsetX;
      const oy = props.isGrid ? 0 : props.offsetY;
      const imgX = (viewX - ox) / s;
      const imgY = (viewY - oy) / s;
      return { x: imgX, y: imgY };
    }

    function handleWheel(e: WheelEvent) {
      if (props.isGrid) return;
      e.preventDefault();
      const coords = getCanvasCoordinates(e);
      if (!coords) return;

      const zoomFactor = e.deltaY < 0 ? 1.15 : 1 / 1.15;
      const minScale = 0.5;
      const maxScale = 10.0;
      const newScale = Math.max(minScale, Math.min(maxScale, props.scale * zoomFactor));

      if (newScale === props.scale) return;

      const imgX = (coords.viewX - props.offsetX) / props.scale;
      const imgY = (coords.viewY - props.offsetY) / props.scale;

      const newOffsetX = coords.viewX - imgX * newScale;
      const newOffsetY = coords.viewY - imgY * newScale;

      emit('update-view', { scale: newScale, offsetX: newOffsetX, offsetY: newOffsetY });
    }

    function onPointerDown(e: PointerEvent) {
      if (props.isGrid) {
        emit('select');
        return;
      }
      const isMiddle = e.button === 1;
      const isPanClick = e.button === 0 && (props.panMode || isSpacePressed.value);

      if (isMiddle || isPanClick) {
        isPanning.value = true;
        dragStartX = e.clientX;
        dragStartY = e.clientY;
        initialOffsetX = props.offsetX;
        initialOffsetY = props.offsetY;
        (e.target as HTMLElement).setPointerCapture(e.pointerId);
        return;
      }

      // Check hit test against strategy tip points or candidate lines on click
      const coordsView = getCanvasCoordinates(e);
      if (coordsView && e.button === 0) {
        const coordsImg = viewportToImageCoords(coordsView.viewX, coordsView.viewY);
        const hitStrategy = findStrategyAt(coordsImg.x, coordsImg.y);
        if (hitStrategy) {
          emit('select-strategy', hitStrategy);
        }
      }
    }

    function onPointerMove(e: PointerEvent) {
      if (props.isGrid) return;
      const coordsView = getCanvasCoordinates(e);
      if (coordsView) {
        mouseViewPos.value = coordsView;
        const coordsImg = viewportToImageCoords(coordsView.viewX, coordsView.viewY);
        mouseImgPos.value = coordsImg;
        emit('update-mouse-pos', coordsImg);

        if (isPanning.value) {
          const dxCss = e.clientX - dragStartX;
          const dyCss = e.clientY - dragStartY;
          const canvas = canvasRef.value;
          if (canvas) {
            const rect = canvas.getBoundingClientRect();
            const scaleX = canvas.width / rect.width;
            const scaleY = canvas.height / rect.height;
            const newOffsetX = initialOffsetX + dxCss * scaleX;
            const newOffsetY = initialOffsetY + dyCss * scaleY;
            emit('update-view', { scale: props.scale, offsetX: newOffsetX, offsetY: newOffsetY });
          }
          return;
        }

        const hoverHit = findStrategyAt(coordsImg.x, coordsImg.y);
        emit('hover-strategy', hoverHit);
        renderCanvas();
      }
    }

    function onPointerUp(e: PointerEvent) {
      if (isPanning.value) {
        isPanning.value = false;
        try {
          (e.target as HTMLElement).releasePointerCapture(e.pointerId);
        } catch (_) {}
      }
    }

    function onPointerLeave() {
      mouseViewPos.value = null;
      mouseImgPos.value = null;
      emit('update-mouse-pos', null);
      emit('hover-strategy', null);
      renderCanvas();
    }

    function handleKeyDown(e: KeyboardEvent) {
      if (e.code === 'Space' && !props.isGrid) {
        isSpacePressed.value = true;
      }
    }

    function handleKeyUp(e: KeyboardEvent) {
      if (e.code === 'Space') {
        isSpacePressed.value = false;
      }
    }

    function findStrategyAt(imgX: number, imgY: number): string | null {
      if (!props.candidateLines || props.candidateLines.length === 0) return null;
      const s = props.isGrid ? 1 : props.scale;
      const hitRadius = Math.max(12, 20 / s);

      let closestStrat: string | null = null;
      let minDistance = hitRadius;

      props.candidateLines.forEach((cand) => {
        if (!cand.strategy_name) return;
        if (cand.tip_point) {
          const dist = Math.hypot(cand.tip_point.x - imgX, cand.tip_point.y - imgY);
          if (dist < minDistance) {
            minDistance = dist;
            closestStrat = cand.strategy_name;
          }
        }
      });

      return closestStrat;
    }

    function drawMagnifierLoupe(ctx: CanvasRenderingContext2D, width: number, height: number) {
      if (!props.showMagnifier || !mouseViewPos.value || !mouseImgPos.value || !currentImg.value) return;

      const cx = mouseViewPos.value.viewX;
      const cy = mouseViewPos.value.viewY;
      const imgX = mouseImgPos.value.x;
      const imgY = mouseImgPos.value.y;

      const radius = 75; // Viewport pixel radius for loupe ring
      const effectiveScale = props.isGrid ? 1 : props.scale;
      const totalLoupeZoom = effectiveScale * props.relativeLoupeZoom;
      const sampleSize = (radius * 2) / totalLoupeZoom; // Image region sampled in image pixels

      // Outer glow shadow ring
      ctx.save();
      ctx.beginPath();
      ctx.arc(cx, cy, radius + 3, 0, Math.PI * 2);
      ctx.shadowColor = 'rgba(6, 182, 212, 0.6)';
      ctx.shadowBlur = 14;
      ctx.fillStyle = 'rgba(15, 23, 42, 0.9)';
      ctx.fill();
      ctx.restore();

      // Circular clip for loupe lens content
      ctx.save();
      ctx.beginPath();
      ctx.arc(cx, cy, radius, 0, Math.PI * 2);
      ctx.clip();

      // Background fill inside loupe
      ctx.fillStyle = '#090d16';
      ctx.fillRect(cx - radius, cy - radius, radius * 2, radius * 2);

      // Draw magnified image slice
      ctx.drawImage(
        currentImg.value,
        imgX - sampleSize / 2,
        imgY - sampleSize / 2,
        sampleSize,
        sampleSize,
        cx - radius,
        cy - radius,
        radius * 2,
        radius * 2
      );

      // Draw Projected Board Wires inside Loupe
      if (props.showWireOverlay && props.projectedWires && props.projectedWires.length > 0) {
        ctx.save();
        props.projectedWires.forEach((wire) => {
          if (wire.a && wire.b) {
            const lx1 = cx + ((wire.a.x - imgX) / (sampleSize / 2)) * radius;
            const ly1 = cy + ((wire.a.y - imgY) / (sampleSize / 2)) * radius;
            const lx2 = cx + ((wire.b.x - imgX) / (sampleSize / 2)) * radius;
            const ly2 = cy + ((wire.b.y - imgY) / (sampleSize / 2)) * radius;
            ctx.beginPath();
            ctx.moveTo(lx1, ly1);
            ctx.lineTo(lx2, ly2);
            ctx.strokeStyle = 'rgba(168, 85, 247, 0.8)';
            ctx.lineWidth = 1.8;
            ctx.setLineDash([4, 3]);
            ctx.stroke();
          }
        });
        ctx.restore();
      }

      // Draw Candidate Lines & Strategy Markers inside Loupe
      if (props.showCandidateLines && props.candidateLines && props.candidateLines.length > 0) {
        ctx.save();
        props.candidateLines.forEach((cand) => {
          const color = getStrategyColor(cand.strategy_name);
          const isWinner = isWinningCandidate(cand, props.dartLine);
          const isFocused =
            (props.selectedStrategy === 'all' || props.selectedStrategy === cand.strategy_name) &&
            (!props.hoveredStrategy || props.hoveredStrategy === cand.strategy_name);

          const opacity = isFocused ? 1.0 : 0.25;

          if (cand.line && cand.line.a && cand.line.b) {
            const lx1 = cx + ((cand.line.a.x - imgX) / (sampleSize / 2)) * radius;
            const ly1 = cy + ((cand.line.a.y - imgY) / (sampleSize / 2)) * radius;
            const lx2 = cx + ((cand.line.b.x - imgX) / (sampleSize / 2)) * radius;
            const ly2 = cy + ((cand.line.b.y - imgY) / (sampleSize / 2)) * radius;

            ctx.beginPath();
            ctx.moveTo(lx1, ly1);
            ctx.lineTo(lx2, ly2);
            ctx.strokeStyle = color;
            ctx.globalAlpha = opacity;
            ctx.lineWidth = isFocused ? (isWinner ? 3.5 : 2.5) : 1.5;
            if (!isWinner) ctx.setLineDash([4, 4]);
            ctx.stroke();
            ctx.setLineDash([]);
          }

          if (cand.tip_point) {
            const tx = cx + ((cand.tip_point.x - imgX) / (sampleSize / 2)) * radius;
            const ty = cy + ((cand.tip_point.y - imgY) / (sampleSize / 2)) * radius;

            ctx.beginPath();
            ctx.arc(tx, ty, isFocused ? 6 : 4, 0, Math.PI * 2);
            ctx.fillStyle = color;
            ctx.globalAlpha = opacity;
            ctx.fill();
            ctx.lineWidth = 1.5;
            ctx.strokeStyle = '#ffffff';
            ctx.stroke();
          }
        });
        ctx.restore();
      }

      // Draw Main PCA Line inside Loupe
      if (props.showLineOverlay && props.dartLine && props.dartLine.a && props.dartLine.b) {
        ctx.save();
        const { a, b } = props.dartLine;
        const lx1 = cx + ((a.x - imgX) / (sampleSize / 2)) * radius;
        const ly1 = cy + ((a.y - imgY) / (sampleSize / 2)) * radius;
        const lx2 = cx + ((b.x - imgX) / (sampleSize / 2)) * radius;
        const ly2 = cy + ((b.y - imgY) / (sampleSize / 2)) * radius;

        ctx.beginPath();
        ctx.moveTo(lx1, ly1);
        ctx.lineTo(lx2, ly2);
        ctx.strokeStyle = '#f43f5e';
        ctx.lineWidth = 3.5;
        ctx.stroke();

        ctx.beginPath(); ctx.arc(lx1, ly1, 5, 0, Math.PI * 2); ctx.fillStyle = '#f43f5e'; ctx.fill(); ctx.stroke();
        ctx.beginPath(); ctx.arc(lx2, ly2, 5, 0, Math.PI * 2); ctx.fillStyle = '#3b82f6'; ctx.fill(); ctx.stroke();
        ctx.restore();
      }

      // Crosshairs at exact center
      ctx.lineWidth = 2;
      ctx.strokeStyle = 'rgba(0, 0, 0, 0.85)';
      ctx.beginPath();
      ctx.moveTo(cx - radius, cy); ctx.lineTo(cx + radius, cy);
      ctx.moveTo(cx, cy - radius); ctx.lineTo(cx, cy + radius);
      ctx.stroke();

      ctx.lineWidth = 1.2;
      ctx.strokeStyle = '#06b6d4'; // Cyan
      ctx.beginPath();
      ctx.moveTo(cx - radius, cy); ctx.lineTo(cx - 5, cy);
      ctx.moveTo(cx + 5, cy); ctx.lineTo(cx + radius, cy);
      ctx.moveTo(cx, cy - radius); ctx.lineTo(cx, cy - 5);
      ctx.moveTo(cx, cy + 5); ctx.lineTo(cx, cy + radius);
      ctx.stroke();

      // Center target dot
      ctx.beginPath();
      ctx.arc(cx, cy, 2.5, 0, Math.PI * 2);
      ctx.fillStyle = '#06b6d4';
      ctx.fill();
      ctx.strokeStyle = '#ffffff';
      ctx.lineWidth = 1;
      ctx.stroke();

      ctx.restore(); // Restore clip

      // Outer Rim Border with Glow
      ctx.beginPath();
      ctx.arc(cx, cy, radius, 0, Math.PI * 2);
      ctx.lineWidth = 2.5;
      ctx.strokeStyle = '#06b6d4';
      ctx.stroke();

      // Coordinate Badge at bottom of Loupe
      const zoomText = totalLoupeZoom < 10 ? totalLoupeZoom.toFixed(1) : Math.round(totalLoupeZoom);
      const badgeText = `X: ${Math.round(imgX)} Y: ${Math.round(imgY)} (${zoomText}x)`;
      ctx.font = 'bold 11px JetBrains Mono, monospace';
      const textWidth = ctx.measureText(badgeText).width;
      const badgeW = textWidth + 14;
      const badgeH = 18;
      const badgeX = cx - badgeW / 2;
      const badgeY = cy + radius - 22;

      ctx.fillStyle = 'rgba(15, 23, 42, 0.92)';
      ctx.beginPath();
      if (typeof ctx.roundRect === 'function') {
        ctx.roundRect(badgeX, badgeY, badgeW, badgeH, 8);
      } else {
        ctx.rect(badgeX, badgeY, badgeW, badgeH);
      }
      ctx.fill();
      ctx.strokeStyle = 'rgba(6, 182, 212, 0.6)';
      ctx.lineWidth = 1;
      ctx.stroke();

      ctx.fillStyle = '#06b6d4';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText(badgeText, cx, badgeY + badgeH / 2);
    }

    function renderCanvas() {
      const canvas = canvasRef.value;
      if (!canvas) return;
      const ctx = canvas.getContext('2d');
      if (!ctx) return;

      const width = props.width || 640;
      const height = props.height || 480;

      if (canvas.width !== width) canvas.width = width;
      if (canvas.height !== height) canvas.height = height;

      ctx.clearRect(0, 0, width, height);

      ctx.save();

      const s = props.isGrid ? 1 : props.scale;
      const ox = props.isGrid ? 0 : props.offsetX;
      const oy = props.isGrid ? 0 : props.offsetY;

      ctx.translate(ox, oy);
      ctx.scale(s, s);

      // 1. Draw Image or Placeholder
      if (currentImg.value) {
        ctx.drawImage(currentImg.value, 0, 0, width, height);
      } else {
        ctx.fillStyle = '#05070a';
        ctx.fillRect(0, 0, width, height);
        ctx.strokeStyle = '#1e293b';
        ctx.lineWidth = 1;
        for (let x = 0; x < width; x += 40) {
          ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke();
        }
        for (let y = 0; y < height; y += 40) {
          ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke();
        }
      }

      // 2. Draw Projected Board Wires (20 radial lines)
      if (props.showWireOverlay && props.projectedWires && props.projectedWires.length > 0) {
        ctx.save();
        props.projectedWires.forEach((wire) => {
          if (wire.a && wire.b) {
            ctx.beginPath();
            ctx.moveTo(wire.a.x, wire.a.y);
            ctx.lineTo(wire.b.x, wire.b.y);
            ctx.strokeStyle = 'rgba(168, 85, 247, 0.75)';
            ctx.lineWidth = 1.8 / Math.sqrt(s);
            ctx.setLineDash([4, 3]);
            ctx.shadowColor = 'rgba(168, 85, 247, 0.6)';
            ctx.shadowBlur = 6 / s;
            ctx.stroke();
          }
        });
        ctx.restore();
      }

      // 3. Draw Candidate Lines & Strategy Markers
      if (props.showCandidateLines && props.candidateLines && props.candidateLines.length > 0) {
        props.candidateLines.forEach((cand) => {
          const color = getStrategyColor(cand.strategy_name);
          const isWinner = isWinningCandidate(cand, props.dartLine);
          const isFocused =
            (props.selectedStrategy === 'all' || props.selectedStrategy === cand.strategy_name) &&
            (!props.hoveredStrategy || props.hoveredStrategy === cand.strategy_name);

          const opacity = isFocused ? (isWinner ? 0.95 : 0.8) : 0.18;

          ctx.save();
          ctx.globalAlpha = opacity;

          // Draw Candidate Line
          if (cand.line && cand.line.a && cand.line.b) {
            ctx.beginPath();
            ctx.moveTo(cand.line.a.x, cand.line.a.y);
            ctx.lineTo(cand.line.b.x, cand.line.b.y);
            ctx.strokeStyle = color;
            ctx.lineWidth = (isFocused ? (isWinner ? 3.5 : 2.5) : 1.5) / Math.sqrt(s);
            if (!isWinner) ctx.setLineDash([5, 5]);

            if (isFocused) {
              ctx.shadowColor = color;
              ctx.shadowBlur = 8 / s;
            }

            ctx.stroke();
            ctx.setLineDash([]);
          }

          // Draw Tip Point Marker
          if (cand.tip_point) {
            const { x, y } = cand.tip_point;
            const r = (isFocused ? (isWinner ? 7 : 5) : 4) / Math.sqrt(s);

            // Pulsing Outer Aura Ring for focused/winning strategy
            if (isFocused || isWinner) {
              ctx.beginPath();
              ctx.arc(x, y, r + 4 / Math.sqrt(s), 0, Math.PI * 2);
              ctx.fillStyle = color;
              ctx.globalAlpha = opacity * 0.35;
              ctx.fill();
            }

            ctx.beginPath();
            ctx.arc(x, y, r, 0, Math.PI * 2);
            ctx.fillStyle = color;
            ctx.globalAlpha = opacity;
            ctx.fill();
            ctx.lineWidth = (isFocused ? 2 : 1) / Math.sqrt(s);
            ctx.strokeStyle = '#ffffff';
            ctx.stroke();
          }

          // Draw Label Badge for Focused/Winner or Single View
          if (isFocused && (cand.tip_point || cand.line?.a)) {
            const lx = cand.tip_point ? cand.tip_point.x + 8 : cand.line?.a ? cand.line.a.x + 8 : 10;
            const ly = cand.tip_point ? cand.tip_point.y - 8 : cand.line?.a ? cand.line.a.y - 8 : 20;

            const text = `${formatStrategyName(cand.strategy_name)}${cand.confidence ? ` (${(cand.confidence * 100).toFixed(0)}%)` : ''}`;
            const fontSz = Math.max(9, Math.min(13, 11 / Math.sqrt(s)));
            ctx.font = `bold ${fontSz}px JetBrains Mono, monospace`;

            const txtMetrics = ctx.measureText(text);
            const bgW = txtMetrics.width + 10;
            const bgH = fontSz + 6;

            // Label background pill
            ctx.fillStyle = 'rgba(9, 13, 22, 0.85)';
            ctx.beginPath();
            if (typeof ctx.roundRect === 'function') {
              ctx.roundRect(lx - 2, ly - fontSz, bgW, bgH, 4);
            } else {
              ctx.rect(lx - 2, ly - fontSz, bgW, bgH);
            }
            ctx.fill();
            ctx.strokeStyle = color;
            ctx.lineWidth = 1 / Math.sqrt(s);
            ctx.stroke();

            ctx.fillStyle = color;
            ctx.fillText(text, lx + 3, ly - 2);
          }

          ctx.restore();
        });
      }

      // 4. Draw Main PCA Line
      if (props.showLineOverlay && props.dartLine && props.dartLine.a && props.dartLine.b) {
        const { a, b } = props.dartLine;
        ctx.save();
        ctx.beginPath();
        ctx.moveTo(a.x, a.y);
        ctx.lineTo(b.x, b.y);
        ctx.strokeStyle = '#f43f5e';
        ctx.lineWidth = 3.5 / Math.sqrt(s);
        ctx.shadowColor = 'rgba(244, 63, 94, 0.8)';
        ctx.shadowBlur = 10 / s;
        ctx.stroke();

        ctx.beginPath(); ctx.arc(a.x, a.y, 6 / Math.sqrt(s), 0, Math.PI * 2); ctx.fillStyle = '#f43f5e'; ctx.fill(); ctx.strokeStyle = '#ffffff'; ctx.lineWidth = 2 / Math.sqrt(s); ctx.stroke();
        ctx.beginPath(); ctx.arc(b.x, b.y, 6 / Math.sqrt(s), 0, Math.PI * 2); ctx.fillStyle = '#3b82f6'; ctx.fill(); ctx.strokeStyle = '#ffffff'; ctx.lineWidth = 2 / Math.sqrt(s); ctx.stroke();

        if (!props.isGrid) {
          const fontSz = Math.max(10, Math.min(14, 12 / Math.sqrt(s)));
          ctx.font = `bold ${fontSz}px JetBrains Mono, monospace`;
          ctx.fillStyle = '#f43f5e';
          ctx.fillText(`P1 (${a.x.toFixed(0)}, ${a.y.toFixed(0)})`, a.x + 8, a.y - 8);
          ctx.fillStyle = '#60a5fa';
          ctx.fillText(`P2 (${b.x.toFixed(0)}, ${b.y.toFixed(0)})`, b.x + 8, b.y + 16);
        }
        ctx.restore();
      }

      ctx.restore(); // Restore pan/zoom transform

      // 5. Draw Floating Magnifier Loupe Layer over canvas
      drawMagnifierLoupe(ctx, width, height);
    }

    onMounted(() => {
      window.addEventListener('keydown', handleKeyDown);
      window.addEventListener('keyup', handleKeyUp);
      renderCanvas();
    });

    onUnmounted(() => {
      window.removeEventListener('keydown', handleKeyDown);
      window.removeEventListener('keyup', handleKeyUp);
    });

    watch(
      () => [
        props.width,
        props.height,
        props.showLineOverlay,
        props.showWireOverlay,
        props.showCandidateLines,
        props.selectedStrategy,
        props.hoveredStrategy,
        props.showMagnifier,
        props.relativeLoupeZoom,
        props.scale,
        props.offsetX,
        props.offsetY,
        props.dartLine,
        props.projectedWires,
        props.candidateLines,
      ],
      () => {
        renderCanvas();
      },
      { deep: true }
    );

    return () => {
      if (props.isGrid) {
        return h(
          'div',
          {
            class:
              'bg-slate-950 border border-slate-800 rounded-xl overflow-hidden flex flex-col cursor-pointer hover:border-cyan-500/60 transition group shadow-xl relative',
            onClick: () => emit('select'),
          },
          [
            // Card Header
            h(
              'div',
              {
                class:
                  'px-4 py-2.5 bg-slate-900/90 border-b border-slate-800 flex items-center justify-between z-20',
              },
              [
                h('div', { class: 'flex items-center gap-2' }, [
                  h(Camera, { size: 15, class: 'text-cyan-400' }),
                  h(
                    'span',
                    { class: 'text-xs font-bold text-slate-100 font-mono tracking-wide' },
                    props.label || `Cam ${props.camId}`
                  ),
                ]),
                h('div', { class: 'flex items-center gap-2' }, [
                  h(
                    'span',
                    {
                      class: [
                        'px-2 py-0.5 rounded text-[10px] font-bold font-mono uppercase tracking-wider',
                        props.imageType === 'delta'
                          ? 'bg-amber-500/10 border border-amber-500/30 text-amber-400'
                          : props.imageType === 'thresh'
                          ? 'bg-purple-500/10 border border-purple-500/30 text-purple-400'
                          : 'bg-cyan-500/10 border border-cyan-500/30 text-cyan-400',
                      ],
                    },
                    props.imageType || 'Raw'
                  ),
                  props.lineDisagreement
                    ? h(
                        'span',
                        {
                          class:
                            'px-2 py-0.5 rounded text-[10px] font-bold font-mono bg-amber-500/20 text-amber-300 border border-amber-500/40 animate-pulse',
                        },
                        'Disagreement'
                      )
                    : null,
                  props.inlierRatio > 0
                    ? h(
                        'span',
                        {
                          class:
                            'px-2 py-0.5 rounded text-[10px] font-mono text-cyan-300 bg-cyan-950/60 border border-cyan-800/80',
                        },
                        `${(props.inlierRatio * 100).toFixed(0)}% Inlier`
                      )
                    : null,
                ]),
              ]
            ),
            // Card Image Body
            h(
              'div',
              {
                class: 'relative min-h-[220px] h-[260px] bg-black flex items-center justify-center p-1 overflow-hidden',
              },
              [
                loading.value
                  ? h('div', { class: 'flex flex-col items-center gap-2 text-cyan-400' }, [
                      h(RefreshCw, { size: 24, class: 'animate-spin' }),
                      h('span', { class: 'text-[11px] font-mono text-slate-400' }, 'Loading image...'),
                    ])
                  : error.value
                  ? h('div', { class: 'flex flex-col items-center gap-1 text-rose-400 text-center p-3' }, [
                      h(AlertCircle, { size: 26 }),
                      h('span', { class: 'text-[11px] font-mono text-rose-300' }, error.value),
                    ])
                  : h('canvas', {
                      ref: canvasRef,
                      width: props.width || 640,
                      height: props.height || 480,
                      class: 'max-w-full max-h-full object-contain rounded transition group-hover:scale-[1.01]',
                    }),

                h(
                  'div',
                  {
                    class:
                      'absolute inset-0 bg-cyan-500/5 opacity-0 group-hover:opacity-100 transition flex items-center justify-center pointer-events-none z-20',
                  },
                  [
                    h(
                      'span',
                      {
                        class:
                          'px-3 py-1.5 rounded-lg bg-slate-900/90 text-cyan-400 text-xs font-bold font-mono border border-cyan-500/40 shadow-2xl flex items-center gap-1.5',
                      },
                      [h(Maximize2, { size: 13 }), 'Click to Inspect']
                    ),
                  ]
                ),
              ]
            ),
            props.candidateLines && props.candidateLines.some((c) => c.failed || c.fail_reason)
              ? h(
                  'div',
                  {
                    class:
                      'px-3 py-2 bg-rose-950/40 border-t border-rose-900/50 flex flex-col gap-1 text-[11px] font-mono z-20',
                  },
                  props.candidateLines
                    .filter((c) => c.failed || c.fail_reason)
                    .map((c) =>
                      h('div', { class: 'flex items-start gap-1.5 text-rose-300' }, [
                        h(AlertCircle, { size: 13, class: 'text-rose-400 shrink-0 mt-0.5' }),
                        h(
                          'span',
                          { class: 'truncate' },
                          `${formatStrategyName(c.strategy_name)}: ${c.fail_reason || 'Failed'}`
                        ),
                      ])
                    )
                )
              : null,
          ]
        );
      }

      // Single Expanded View Canvas
      return h('div', { class: 'flex flex-col items-center justify-center w-full h-full relative' }, [
        loading.value
          ? h('div', { class: 'flex flex-col items-center gap-3 text-cyan-400 py-16' }, [
              h(RefreshCw, { size: 36, class: 'animate-spin' }),
              h('span', { class: 'text-xs font-mono text-slate-400' }, 'Fetching debug image payload via gRPC...'),
            ])
          : error.value
          ? h('div', { class: 'flex flex-col items-center gap-3 text-rose-500 text-center p-8' }, [
              h(AlertCircle, { size: 40 }),
              h('h4', { class: 'text-sm font-semibold' }, 'Image Fetch Error'),
              h('p', { class: 'text-xs text-slate-400' }, error.value),
            ])
          : h(
              'div',
              {
                class:
                  'relative max-w-full max-h-[64vh] rounded-xl overflow-hidden border border-slate-800 shadow-2xl bg-black flex items-center justify-center select-none',
                style: { cursor: props.panMode ? 'grab' : 'crosshair' },
              },
              [
                h('canvas', {
                  ref: canvasRef,
                  width: props.width || 640,
                  height: props.height || 480,
                  class: 'max-w-full max-h-[64vh] object-contain block rounded-xl touch-none',
                  onWheel: handleWheel,
                  onPointerdown: onPointerDown,
                  onPointermove: onPointerMove,
                  onPointerup: onPointerUp,
                  onPointerleave: onPointerLeave,
                }),
              ]
            ),
      ]);
    };
  },
});

const props = defineProps<{
  event?: CvDebugEvent | null;
  images?: DebugImageInfo[];
  imageId?: string | null;
  title?: string;
}>();

const emit = defineEmits<{
  (e: 'close'): void;
}>();

const viewMode = ref<'grid' | 'single'>('grid');
const activeCamFilter = ref<string>('all');
const activeTypeFilter = ref<string>('all');
const activeImageIndex = ref<number>(0);

// Strategy Selection & Filter State
const selectedStrategy = ref<string>('all');
const hoveredStrategy = ref<string | null>(null);

// Pan & Zoom State
const scale = ref<number>(1);
const offsetX = ref<number>(0);
const offsetY = ref<number>(0);
const panMode = ref<boolean>(false);

// Magnifier Loupe State
const showMagnifier = ref<boolean>(false);
const relativeLoupeZoom = ref<number>(3); // 2x, 3x, 4x, 6x relative magnification
const mouseImgPos = ref<{ x: number; y: number } | null>(null);

// Overlay Toggles
const showLineOverlay = ref<boolean>(true);
const showWireOverlay = ref<boolean>(true);
const showCandidateLines = ref<boolean>(true);

// Extract camera debug data from event if present
const cameraDataList = computed<CameraAnalysisData[]>(() => {
  if (props.event && props.event.camera_analyses && props.event.camera_analyses.length > 0) {
    return props.event.camera_analyses;
  }
  return [];
});

// Normalized images list across all sources
const normalizedImages = computed<DebugImageInfo[]>(() => {
  if (cameraDataList.value.length > 0) {
    const list: DebugImageInfo[] = [];
    cameraDataList.value.forEach((cdd) => {
      if (cdd.images && cdd.images.length > 0) {
        list.push(...cdd.images);
      }
    });
    if (list.length > 0) return list;
  }

  if (props.images && props.images.length > 0) {
    return props.images;
  }
  if (props.imageId) {
    return [
      {
        cam_id: '0',
        image_id: props.imageId,
        image_type: 'raw',
        label: `Debug Frame ${props.imageId.slice(0, 8)}`,
        width: 640,
        height: 480,
      },
    ];
  }
  return [];
});

// Map of camera ID to PCA dart line
const cameraDartLineMap = computed<Record<string, Line | null>>(() => {
  const map: Record<string, Line | null> = {};
  cameraDataList.value.forEach((cdd) => {
    if (cdd.cam_id) {
      map[cdd.cam_id] = cdd.detected_dart_line || null;
    }
  });
  return map;
});

// Map of camera ID to projected wires
const cameraWireMap = computed<Record<string, Line[]>>(() => {
  const map: Record<string, Line[]> = {};
  cameraDataList.value.forEach((cdd) => {
    if (cdd.cam_id) {
      map[cdd.cam_id] = cdd.projected_wires || [];
    }
  });
  return map;
});

// Map of camera ID to candidate lines
const cameraCandidateLinesMap = computed<Record<string, NamedLine[]>>(() => {
  const map: Record<string, NamedLine[]> = {};
  cameraDataList.value.forEach((cdd) => {
    if (cdd.cam_id) {
      map[cdd.cam_id] = cdd.candidate_lines || [];
    }
  });
  return map;
});

// Map of camera ID to line disagreement state
const cameraDisagreementMap = computed<Record<string, boolean>>(() => {
  const map: Record<string, boolean> = {};
  cameraDataList.value.forEach((cdd) => {
    if (cdd.cam_id) {
      map[cdd.cam_id] = !!cdd.line_disagreement;
    }
  });
  return map;
});

// Map of camera ID to inlier ratio
const cameraInlierRatioMap = computed<Record<string, number>>(() => {
  const map: Record<string, number> = {};
  cameraDataList.value.forEach((cdd) => {
    if (cdd.cam_id) {
      map[cdd.cam_id] = cdd.inlier_ratio || 0;
    }
  });
  return map;
});

// Available camera IDs for tabs
const cameraTabs = computed(() => {
  const cams = new Set<string>();
  normalizedImages.value.forEach((img) => {
    if (img.cam_id) cams.add(img.cam_id);
  });
  return Array.from(cams).sort();
});

// Available image types for filter (raw, delta, thresh)
const typeOptions = computed(() => {
  const types = new Set<string>();
  normalizedImages.value.forEach((img) => {
    if (img.image_type) types.add(img.image_type);
  });
  return Array.from(types);
});

// Filtered images list according to selected tab and type filter
const filteredImages = computed(() => {
  return normalizedImages.value.filter((img) => {
    const matchesCam = activeCamFilter.value === 'all' || img.cam_id === activeCamFilter.value;
    const matchesType = activeTypeFilter.value === 'all' || img.image_type === activeTypeFilter.value;
    return matchesCam && matchesType;
  });
});

// Active selected image object in Single View
const activeImage = computed(() => {
  if (filteredImages.value.length === 0) return null;
  const idx = Math.min(activeImageIndex.value, filteredImages.value.length - 1);
  return filteredImages.value[idx] || filteredImages.value[0];
});

// Compute available strategies for active frame/camera for strategy selector pills
const availableStrategies = computed(() => {
  const activeCamId = activeImage.value?.cam_id;
  if (!activeCamId) return [];

  const candidates = cameraCandidateLinesMap.value[activeCamId] || [];
  const dartLine = cameraDartLineMap.value[activeCamId] || null;

  const map = new Map<
    string,
    {
      name: string;
      color: string;
      confidence: number;
      isWinning: boolean;
      failed: boolean;
      failReason: string;
      candidate: NamedLine;
    }
  >();

  candidates.forEach((cand) => {
    if (!cand.strategy_name) return;
    const sName = cand.strategy_name;
    const color = getStrategyColor(sName);
    const isWinner = isWinningCandidate(cand, dartLine);

    if (!map.has(sName)) {
      map.set(sName, {
        name: sName,
        color,
        confidence: cand.confidence || 0,
        isWinning: isWinner,
        failed: !!cand.failed,
        failReason: cand.fail_reason || '',
        candidate: cand,
      });
    } else {
      const existing = map.get(sName)!;
      if (isWinner) existing.isWinning = true;
      if ((cand.confidence || 0) > existing.confidence) existing.confidence = cand.confidence || 0;
      if (cand.failed) {
        existing.failed = true;
        if (cand.fail_reason) existing.failReason = cand.fail_reason;
      }
    }
  });

  return Array.from(map.values());
});

const isModalOpen = computed(() => normalizedImages.value.length > 0 || !!props.event);

watch(
  () => [props.event, props.images],
  () => {
    activeImageIndex.value = 0;
    selectedStrategy.value = 'all';
    resetView();
    if (normalizedImages.value.length > 1) {
      viewMode.value = 'grid';
    } else {
      viewMode.value = 'single';
    }
  },
  { immediate: true }
);

watch(activeImage, () => {
  resetView();
});

function resetView() {
  scale.value = 1;
  offsetX.value = 0;
  offsetY.value = 0;
  panMode.value = false;
}

function zoomIn() {
  scale.value = Math.min(10, Math.round(scale.value * 1.25 * 100) / 100);
}

function zoomOut() {
  scale.value = Math.max(0.5, Math.round((scale.value / 1.25) * 100) / 100);
}

function handleKeyDown(e: KeyboardEvent) {
  if (e.key === 'Escape' && isModalOpen.value) {
    emit('close');
  } else if (e.key === 'ArrowRight' && viewMode.value === 'single' && filteredImages.value.length > 1) {
    activeImageIndex.value = (activeImageIndex.value + 1) % filteredImages.value.length;
  } else if (e.key === 'ArrowLeft' && viewMode.value === 'single' && filteredImages.value.length > 1) {
    activeImageIndex.value =
      (activeImageIndex.value - 1 + filteredImages.value.length) % filteredImages.value.length;
  } else if (e.key === '+' || e.key === '=') {
    if (viewMode.value === 'single') zoomIn();
  } else if (e.key === '-') {
    if (viewMode.value === 'single') zoomOut();
  } else if (e.key === 'r' || e.key === 'R' || e.key === '0') {
    if (viewMode.value === 'single') resetView();
  } else if (e.key === 'm' || e.key === 'M') {
    if (viewMode.value === 'single') showMagnifier.value = !showMagnifier.value;
  }
}

onMounted(() => {
  window.addEventListener('keydown', handleKeyDown);
});

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeyDown);
});

function selectGridItem(img: DebugImageInfo) {
  const idx = filteredImages.value.findIndex((i) => i.image_id === img.image_id);
  if (idx !== -1) {
    activeImageIndex.value = idx;
  }
  viewMode.value = 'single';
}

function updateView(newView: { scale: number; offsetX: number; offsetY: number }) {
  scale.value = Math.round(newView.scale * 100) / 100;
  offsetX.value = Math.round(newView.offsetX);
  offsetY.value = Math.round(newView.offsetY);
}

function toggleStrategy(strategyName: string) {
  if (selectedStrategy.value === strategyName) {
    selectedStrategy.value = 'all';
  } else {
    selectedStrategy.value = strategyName;
  }
}
</script>

<template>
  <div
    v-if="isModalOpen"
    class="fixed inset-0 bg-black/85 backdrop-blur-md z-[1000] flex items-center justify-center p-3 md:p-5 select-none"
    @click="emit('close')"
  >
    <div
      class="bg-slate-900 border border-slate-800 rounded-2xl max-w-6xl w-full max-h-[96vh] flex flex-col shadow-2xl overflow-hidden"
      @click.stop
    >
      <!-- Modal Header -->
      <div class="flex flex-wrap items-center justify-between px-5 py-3.5 border-b border-slate-800 bg-slate-950/80 gap-3">
        <div class="flex items-center gap-3">
          <div class="p-2 bg-cyan-500/10 border border-cyan-500/30 rounded-xl text-cyan-400">
            <Layers :size="22" />
          </div>
          <div>
            <h3 class="text-base font-bold text-slate-100 flex items-center gap-2">
              {{ title || 'Multi-Camera Debug Inspection' }}
              <span
                v-if="event?.stage_name"
                class="text-xs px-2.5 py-0.5 rounded-full bg-cyan-500/20 text-cyan-300 font-mono border border-cyan-500/30"
              >
                Stage: {{ event.stage_name }}
              </span>
              <span
                v-if="event?.has_disagreement"
                class="text-xs px-2.5 py-0.5 rounded-full bg-amber-500/20 text-amber-300 font-mono border border-amber-500/40 animate-pulse flex items-center gap-1"
              >
                <AlertCircle :size="12" /> Disagreement
              </span>
              <span class="text-xs px-2 py-0.5 rounded-full bg-slate-800 text-slate-400 font-mono">
                {{ normalizedImages.length }} {{ normalizedImages.length === 1 ? 'Frame' : 'Frames' }}
              </span>
            </h3>
            <span v-if="activeImage" class="text-xs font-mono text-slate-400">
              Active: {{ activeImage.label || activeImage.image_id }}
            </span>
          </div>
        </div>

        <!-- Header View Toggles & Global Controls -->
        <div class="flex flex-wrap items-center gap-3">
          <!-- SVG / Canvas Overlay Toggle Checkboxes -->
          <div class="flex items-center gap-3 bg-slate-950 px-3 py-1.5 rounded-xl border border-slate-800 text-xs font-mono">
            <span class="text-slate-400 font-semibold flex items-center gap-1">
              <Crosshair :size="13" class="text-cyan-400" /> Overlays:
            </span>
            <label class="flex items-center gap-1.5 cursor-pointer text-slate-300 hover:text-cyan-300">
              <input v-model="showLineOverlay" type="checkbox" class="accent-cyan-500 rounded cursor-pointer" />
              <span>PCA Line</span>
            </label>
            <label class="flex items-center gap-1.5 cursor-pointer text-slate-300 hover:text-emerald-300">
              <input v-model="showCandidateLines" type="checkbox" class="accent-emerald-500 rounded cursor-pointer" />
              <span>Candidates</span>
            </label>
            <label class="flex items-center gap-1.5 cursor-pointer text-slate-300 hover:text-purple-300">
              <input v-model="showWireOverlay" type="checkbox" class="accent-purple-500 rounded cursor-pointer" />
              <span>Board Wires</span>
            </label>
          </div>

          <!-- Grid vs Single View Toggle -->
          <div v-if="normalizedImages.length > 1" class="flex bg-slate-950 p-1 rounded-xl border border-slate-800 text-xs font-semibold">
            <button
              class="flex items-center gap-1.5 px-3 py-1 rounded-lg transition cursor-pointer"
              :class="viewMode === 'grid' ? 'bg-cyan-500/20 text-cyan-400 border border-cyan-500/30 font-bold' : 'text-slate-400 hover:text-slate-200'"
              @click="viewMode = 'grid'"
            >
              <Grid :size="14" />
              Grid
            </button>
            <button
              class="flex items-center gap-1.5 px-3 py-1 rounded-lg transition cursor-pointer"
              :class="viewMode === 'single' ? 'bg-cyan-500/20 text-cyan-400 border border-cyan-500/30 font-bold' : 'text-slate-400 hover:text-slate-200'"
              @click="viewMode = 'single'"
            >
              <Maximize2 :size="14" />
              Single
            </button>
          </div>

          <button
            class="p-2 rounded-xl text-slate-400 hover:text-slate-100 hover:bg-slate-800 transition cursor-pointer"
            title="Close viewer (Esc)"
            @click="emit('close')"
          >
            <X :size="20" />
          </button>
        </div>
      </div>

      <!-- Sub-Navigation Filters & Strategy Selection Pills Bar -->
      <div class="px-5 py-2 border-b border-slate-800 bg-slate-950/60 flex flex-wrap items-center justify-between gap-3 text-xs">
        <!-- Camera Tabs -->
        <div v-if="normalizedImages.length > 1" class="flex items-center gap-1.5 overflow-x-auto py-0.5">
          <span class="text-slate-500 font-semibold mr-1 flex items-center gap-1">
            <Camera :size="13" /> Cameras:
          </span>
          <button
            class="px-2.5 py-1 rounded-lg font-mono font-medium transition cursor-pointer"
            :class="activeCamFilter === 'all' ? 'bg-cyan-500/20 text-cyan-400 border border-cyan-500/40 font-bold' : 'bg-slate-800/80 text-slate-400 hover:bg-slate-800 hover:text-slate-200'"
            @click="activeCamFilter = 'all'"
          >
            All ({{ normalizedImages.length }})
          </button>
          <button
            v-for="camId in cameraTabs"
            :key="camId"
            class="px-2.5 py-1 rounded-lg font-mono font-medium transition cursor-pointer"
            :class="activeCamFilter === camId ? 'bg-cyan-500/20 text-cyan-400 border border-cyan-500/40 font-bold' : 'bg-slate-800/80 text-slate-400 hover:bg-slate-800 hover:text-slate-200'"
            @click="activeCamFilter = camId"
          >
            Cam {{ camId }}
          </button>
        </div>

        <!-- Strategy Selection Selector Pills -->
        <div v-if="availableStrategies.length > 0" class="flex items-center gap-1.5 overflow-x-auto py-0.5">
          <span class="text-slate-400 font-semibold mr-1 flex items-center gap-1 font-mono">
            <Sliders :size="13" class="text-cyan-400" /> Strategies:
          </span>
          <button
            class="px-2.5 py-1 rounded-lg font-mono font-medium transition cursor-pointer flex items-center gap-1"
            :class="selectedStrategy === 'all' ? 'bg-cyan-500/20 text-cyan-300 border border-cyan-500/40 font-bold' : 'bg-slate-800/80 text-slate-400 hover:bg-slate-800 hover:text-slate-200'"
            @click="selectedStrategy = 'all'"
          >
            All Strategies
          </button>
          <button
            v-for="strat in availableStrategies"
            :key="strat.name"
            class="px-2.5 py-1 rounded-lg font-mono text-xs font-semibold transition cursor-pointer flex items-center gap-1.5 border"
            :style="{
              borderColor: selectedStrategy === strat.name ? strat.color : `${strat.color}40`,
              backgroundColor: selectedStrategy === strat.name ? `${strat.color}25` : 'rgba(15, 23, 42, 0.6)',
              color: selectedStrategy === strat.name ? '#ffffff' : strat.color,
            }"
            @click="toggleStrategy(strat.name)"
            @mouseenter="hoveredStrategy = strat.name"
            @mouseleave="hoveredStrategy = null"
          >
            <span
              class="w-2 h-2 rounded-full shadow-sm"
              :style="{ backgroundColor: strat.color }"
            ></span>
            <span>{{ formatStrategyName(strat.name) }}</span>
            <span
              v-if="strat.confidence"
              class="px-1 py-0.2 rounded text-[10px] bg-black/40 text-slate-300 font-mono"
            >
              {{ (strat.confidence * 100).toFixed(0) }}%
            </span>
            <Award v-if="strat.isWinning" :size="12" class="text-amber-400 ml-0.5" title="Detected Winner" />
          </button>
        </div>

        <!-- Image Type Toggle (Raw / Delta / Thresh) -->
        <div v-if="typeOptions.length > 1" class="flex items-center gap-1.5 ml-auto">
          <span class="text-slate-500 font-semibold mr-1 flex items-center gap-1">
            <ImageIcon :size="13" /> Type:
          </span>
          <button
            class="px-2.5 py-1 rounded-lg font-mono capitalize transition cursor-pointer"
            :class="activeTypeFilter === 'all' ? 'bg-slate-800 text-slate-100 font-bold border border-slate-700' : 'text-slate-400 hover:text-slate-200'"
            @click="activeTypeFilter = 'all'"
          >
            All
          </button>
          <button
            v-for="t in typeOptions"
            :key="t"
            class="px-2.5 py-1 rounded-lg font-mono capitalize transition cursor-pointer"
            :class="activeTypeFilter === t ? 'bg-cyan-500/20 text-cyan-400 font-bold border border-cyan-500/30' : 'text-slate-400 hover:text-slate-200'"
            @click="activeTypeFilter = t"
          >
            {{ t }}
          </button>
        </div>
      </div>

      <!-- Single View Workbench Controls Bar (Zoom, Pan, Loupe Magnifier) -->
      <div
        v-if="viewMode === 'single' && activeImage"
        class="px-5 py-2 border-b border-slate-800 bg-slate-950 flex flex-wrap items-center justify-between gap-3 text-xs"
      >
        <!-- Pan & Zoom Control Tools -->
        <div class="flex items-center gap-2">
          <span class="text-slate-400 font-semibold flex items-center gap-1 font-mono">
            <ZoomIn :size="13" class="text-cyan-400" /> Zoom & Pan:
          </span>
          <div class="flex items-center bg-slate-900 border border-slate-800 rounded-lg p-0.5">
            <button
              class="p-1 text-slate-300 hover:text-cyan-400 hover:bg-slate-800 rounded transition cursor-pointer"
              title="Zoom Out (-)"
              @click="zoomOut"
            >
              <ZoomOut :size="14" />
            </button>
            <button
              class="px-2 py-0.5 text-cyan-300 font-mono font-bold hover:text-white transition cursor-pointer"
              title="Click to reset zoom to 100% (R / 0)"
              @click="resetView"
            >
              {{ Math.round(scale * 100) }}%
            </button>
            <button
              class="p-1 text-slate-300 hover:text-cyan-400 hover:bg-slate-800 rounded transition cursor-pointer"
              title="Zoom In (+)"
              @click="zoomIn"
            >
              <ZoomIn :size="14" />
            </button>
          </div>

          <button
            class="px-2.5 py-1 rounded-lg font-mono text-xs font-semibold flex items-center gap-1.5 transition cursor-pointer border"
            :class="panMode ? 'bg-cyan-500/20 text-cyan-300 border-cyan-500/40 font-bold' : 'bg-slate-900 text-slate-400 border-slate-800 hover:text-slate-200'"
            title="Pan Mode (Drag image / Hold Spacebar)"
            @click="panMode = !panMode"
          >
            <Hand :size="13" />
            <span>Pan Tool</span>
          </button>

          <button
            class="px-2.5 py-1 rounded-lg font-mono text-xs font-semibold flex items-center gap-1.5 transition cursor-pointer border"
            :class="scale !== 1 || offsetX !== 0 || offsetY !== 0 ? 'bg-amber-500/20 text-amber-300 border-amber-500/40' : 'bg-slate-900 text-slate-500 border-slate-800'"
            title="Reset Pan & Zoom (R)"
            @click="resetView"
          >
            <RotateCcw :size="13" />
            <span>Reset View</span>
          </button>
        </div>

        <!-- Magnifier Loupe Tool Controls -->
        <div class="flex items-center gap-2">
          <button
            class="px-3 py-1 rounded-lg font-mono text-xs font-semibold flex items-center gap-1.5 transition cursor-pointer border"
            :class="showMagnifier ? 'bg-cyan-500/20 text-cyan-300 border-cyan-500/40 font-bold shadow-lg shadow-cyan-500/10' : 'bg-slate-900 text-slate-400 border-slate-800 hover:text-slate-200'"
            title="Toggle Magnifier Loupe Lens (M)"
            @click="showMagnifier = !showMagnifier"
          >
            <Crosshair :size="13" class="text-cyan-400" />
            <span>Magnifier Loupe</span>
          </button>

          <!-- Loupe Magnification Level Selector -->
          <div v-if="showMagnifier" class="flex items-center bg-slate-900 border border-slate-800 rounded-lg p-0.5 text-[11px] font-mono">
            <span class="text-slate-500 px-1.5 font-semibold">Loupe Boost:</span>
            <button
              v-for="z in [2, 3, 4, 6]"
              :key="z"
              class="px-1.5 py-0.5 rounded transition cursor-pointer font-bold"
              :class="relativeLoupeZoom === z ? 'bg-cyan-500 text-slate-950' : 'text-slate-400 hover:text-slate-200'"
              @click="relativeLoupeZoom = z"
            >
              {{ z }}x
            </button>
          </div>
        </div>
      </div>

      <!-- Modal Main Content Body -->
      <div class="p-5 flex-1 bg-black/95 overflow-y-auto min-h-[420px] max-h-[74vh]">
        <!-- Grid View -->
        <div v-if="viewMode === 'grid'">
          <div v-if="filteredImages.length > 0" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
            <DebugFrameCard
              v-for="img in filteredImages"
              :key="img.image_id"
              :image-id="img.image_id"
              :label="img.label"
              :cam-id="img.cam_id"
              :image-type="img.image_type"
              :width="img.width || 640"
              :height="img.height || 480"
              :dart-line="cameraDartLineMap[img.cam_id] || null"
              :projected-wires="cameraWireMap[img.cam_id] || []"
              :candidate-lines="cameraCandidateLinesMap[img.cam_id] || []"
              :line-disagreement="cameraDisagreementMap[img.cam_id] || false"
              :inlier-ratio="cameraInlierRatioMap[img.cam_id] || 0"
              :show-line-overlay="showLineOverlay"
              :show-wire-overlay="showWireOverlay"
              :show-candidate-lines="showCandidateLines"
              :selected-strategy="selectedStrategy"
              :hovered-strategy="hoveredStrategy"
              :show-magnifier="false"
              :is-grid="true"
              @select="selectGridItem(img)"
            />
          </div>
          <div v-else class="flex flex-col items-center justify-center p-16 text-slate-500 text-sm">
            <ImageIcon :size="40" class="mb-3 opacity-30" />
            <span>No debug images available for this event</span>
          </div>
        </div>

        <!-- Single View -->
        <div v-else-if="viewMode === 'single' && activeImage" class="flex flex-col items-center justify-center h-full relative">
          <!-- Previous / Next Controls -->
          <button
            v-if="filteredImages.length > 1"
            class="absolute left-2 top-1/2 -translate-y-1/2 p-3 rounded-full bg-slate-900/90 border border-slate-700 text-slate-200 hover:bg-cyan-500/20 hover:text-cyan-400 transition cursor-pointer shadow-2xl z-20"
            title="Previous Frame (Left Arrow)"
            @click="activeImageIndex = (activeImageIndex - 1 + filteredImages.length) % filteredImages.length"
          >
            <ChevronLeft :size="24" />
          </button>

          <DebugFrameCard
            :key="activeImage.image_id"
            :image-id="activeImage.image_id"
            :label="activeImage.label"
            :cam-id="activeImage.cam_id"
            :image-type="activeImage.image_type"
            :width="activeImage.width || 640"
            :height="activeImage.height || 480"
            :dart-line="cameraDartLineMap[activeImage.cam_id] || null"
            :projected-wires="cameraWireMap[activeImage.cam_id] || []"
            :candidate-lines="cameraCandidateLinesMap[activeImage.cam_id] || []"
            :line-disagreement="cameraDisagreementMap[activeImage.cam_id] || false"
            :inlier-ratio="cameraInlierRatioMap[activeImage.cam_id] || 0"
            :show-line-overlay="showLineOverlay"
            :show-wire-overlay="showWireOverlay"
            :show-candidate-lines="showCandidateLines"
            :selected-strategy="selectedStrategy"
            :hovered-strategy="hoveredStrategy"
            :show-magnifier="showMagnifier"
            :relative-loupe-zoom="relativeLoupeZoom"
            :scale="scale"
            :offset-x="offsetX"
            :offset-y="offsetY"
            :pan-mode="panMode"
            :is-grid="false"
            @select-strategy="toggleStrategy"
            @hover-strategy="(strat) => (hoveredStrategy = strat)"
            @update-view="updateView"
            @update-mouse-pos="(pos) => (mouseImgPos = pos)"
          />

          <button
            v-if="filteredImages.length > 1"
            class="absolute right-2 top-1/2 -translate-y-1/2 p-3 rounded-full bg-slate-900/90 border border-slate-700 text-slate-200 hover:bg-cyan-500/20 hover:text-cyan-400 transition cursor-pointer shadow-2xl z-20"
            title="Next Frame (Right Arrow)"
            @click="activeImageIndex = (activeImageIndex + 1) % filteredImages.length"
          >
            <ChevronRight :size="24" />
          </button>

          <!-- Single View Footer Controls & Strategy Inspection Cards -->
          <div class="mt-4 flex flex-col gap-3 w-full">
            <!-- Footer Details Bar -->
            <div class="flex flex-wrap items-center justify-between w-full px-4 py-2.5 bg-slate-950/90 border border-slate-800 rounded-xl text-xs font-mono gap-3">
              <div class="flex flex-wrap items-center gap-3 text-slate-300">
                <span class="text-cyan-400 font-bold flex items-center gap-1">
                  <Camera :size="14" /> Cam {{ activeImage.cam_id }}
                </span>
                <span class="text-slate-600">•</span>
                <span class="capitalize text-slate-300">Type: {{ activeImage.image_type || 'raw' }}</span>
                <span class="text-slate-600">•</span>
                <span class="text-slate-400">Res: {{ activeImage.width || 640 }}x{{ activeImage.height || 480 }}</span>
                <span v-if="mouseImgPos" class="text-slate-600">•</span>
                <span v-if="mouseImgPos" class="text-cyan-300 font-bold">
                  Cursor: ({{ Math.round(mouseImgPos.x) }}, {{ Math.round(mouseImgPos.y) }})
                </span>
              </div>

              <div class="flex items-center gap-3">
                <span v-if="selectedStrategy !== 'all'" class="text-amber-400 font-bold flex items-center gap-1">
                  Filter: {{ formatStrategyName(selectedStrategy) }}
                </span>
                <span v-if="filteredImages.length > 1" class="text-slate-400 font-semibold">
                  {{ activeImageIndex + 1 }} / {{ filteredImages.length }}
                </span>
              </div>
            </div>

            <!-- Candidate Strategies Comparison Cards Panel -->
            <div v-if="availableStrategies.length > 0" class="flex flex-col gap-2 bg-slate-950/80 border border-slate-800 rounded-xl p-3">
              <div class="flex items-center justify-between text-xs text-slate-400 font-mono font-semibold px-1">
                <span class="flex items-center gap-1.5 text-slate-200">
                  <Sliders :size="14" class="text-cyan-400" /> Candidate Strategies ({{ availableStrategies.length }})
                </span>
                <span class="text-slate-500 text-[11px]">Click candidate card to isolate strategy line</span>
              </div>

              <div class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-2.5">
                <div
                  v-for="strat in availableStrategies"
                  :key="strat.name"
                  class="p-2.5 rounded-lg border transition cursor-pointer flex flex-col gap-1.5"
                  :style="{
                    borderColor: selectedStrategy === strat.name ? strat.color : `${strat.color}35`,
                    backgroundColor: selectedStrategy === strat.name ? `${strat.color}15` : 'rgba(15, 23, 42, 0.7)',
                  }"
                  @click="toggleStrategy(strat.name)"
                  @mouseenter="hoveredStrategy = strat.name"
                  @mouseleave="hoveredStrategy = null"
                >
                  <div class="flex items-center justify-between">
                    <div class="flex items-center gap-2">
                      <span class="w-2.5 h-2.5 rounded-full" :style="{ backgroundColor: strat.color }"></span>
                      <span class="text-xs font-bold font-mono text-slate-100">
                        {{ formatStrategyName(strat.name) }}
                      </span>
                    </div>
                    <div class="flex items-center gap-1.5">
                      <span
                        v-if="strat.isWinning"
                        class="px-2 py-0.5 rounded text-[10px] font-bold font-mono bg-amber-500/20 text-amber-300 border border-amber-500/40 flex items-center gap-1"
                      >
                        <Award :size="11" /> Winner
                      </span>
                      <span
                        v-if="strat.failed || strat.candidate.failed"
                        class="px-2 py-0.5 rounded text-[10px] font-bold font-mono bg-rose-500/20 text-rose-300 border border-rose-500/40 flex items-center gap-1"
                      >
                        <AlertCircle :size="11" /> Failed
                      </span>
                    </div>
                  </div>

                  <div class="flex items-center justify-between text-[11px] font-mono text-slate-400">
                    <span>Confidence:</span>
                    <span class="font-bold text-slate-200">{{ (strat.confidence * 100).toFixed(0) }}%</span>
                  </div>

                  <!-- Confidence Bar -->
                  <div class="w-full bg-slate-900 rounded-full h-1.5 overflow-hidden">
                    <div
                      class="h-full rounded-full transition-all"
                      :style="{ width: `${strat.confidence * 100}%`, backgroundColor: strat.color }"
                    ></div>
                  </div>

                  <div v-if="strat.candidate.tip_point" class="text-[11px] font-mono text-slate-400 flex items-center justify-between">
                    <span>Tip Coord:</span>
                    <span class="text-cyan-300 font-medium">
                      ({{ Math.round(strat.candidate.tip_point.x) }}, {{ Math.round(strat.candidate.tip_point.y) }})
                    </span>
                  </div>

                  <!-- Fail Reason Message -->
                  <div
                    v-if="strat.failReason || strat.candidate.fail_reason"
                    class="mt-1 p-2 rounded bg-rose-950/50 border border-rose-900/60 text-[11px] font-mono text-rose-300 flex items-start gap-1.5"
                  >
                    <AlertCircle :size="13" class="text-rose-400 shrink-0 mt-0.5" />
                    <span>{{ strat.failReason || strat.candidate.fail_reason }}</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <div v-else class="flex flex-col items-center justify-center p-12 text-slate-500 text-sm">
          No debug images match the selected filter.
        </div>
      </div>
    </div>
  </div>
</template>
