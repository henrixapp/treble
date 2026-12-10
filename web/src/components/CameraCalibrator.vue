<script setup lang="ts">
import { ref, onMounted, onUnmounted, watch, computed } from 'vue';
import {
  Corner,
  CORNER_NAMES,
  OUTSIDE_CORNER_NAMES,
  TREBLE_CORNER_NAMES,
  ALL_CORNER_NAMES,
  BoardConfig,
  CalibrationWireframe,
} from '../types/service';
import { trebleClient } from '../client';
import {
  Save, RefreshCw, Crosshair, ZoomIn, ZoomOut, Hand, RotateCcw, RotateCw,
  Keyboard, CheckCircle2, ChevronLeft, ChevronRight, X, Sparkles, AlertTriangle
} from 'lucide-vue-next';
import { imageToDataUrl } from '../utils/imageUtils';
import { useStreamSystemStatus } from '../composables/useStreamSystemStatus';
import type { CameraStatus } from '../proto/service';

const { status: systemStatus } = useStreamSystemStatus();
const cameraStatusById = computed<Record<string, CameraStatus>>(() => {
  const map: Record<string, CameraStatus> = {};
  for (const cs of systemStatus.value?.camera_statuses ?? []) {
    map[cs.cam_id] = cs;
  }
  return map;
});
const selectedCamStatus = computed<CameraStatus | null>(
  () => cameraStatusById.value[selectedCam.value] ?? null
);

const selectedCam = ref<string>('1-1.2');
const availableCameras = ref<{ cam_id: string; dev_path: string }[]>([]);
const corners = ref<Corner[]>([]);
const activeCorner = ref<string>(OUTSIDE_CORNER_NAMES[0]);
const ringFilter = ref<'outside' | 'treble' | 'all'>('outside');
const imageSrc = ref<string | null>(null);
const autoDetecting = ref<boolean>(false);

async function loadCameraList() {
  try {
    const list = await trebleClient.listCameras();
    if (list && list.length > 0) {
      availableCameras.value = list;
      if (!list.some((c) => c.cam_id === selectedCam.value)) {
        selectedCam.value = list[0].cam_id;
      }
    }
  } catch (e) {
    console.warn('Failed to load camera list', e);
  }
}
const saving = ref<boolean>(false);
const message = ref<string | null>(null);
const canvasRef = ref<HTMLCanvasElement | null>(null);

// Image intrinsic resolution & image element state
const currentImg = ref<HTMLImageElement | null>(null);
const canvasWidth = ref<number>(640);
const canvasHeight = ref<number>(480);

// Pan & Zoom state
const scale = ref<number>(1);
const offsetX = ref<number>(0);
const offsetY = ref<number>(0);
const panMode = ref<boolean>(false);
const isPanning = ref<boolean>(false);
const isSpacePressed = ref<boolean>(false);

// Interactive Marker Dragging state
const isDraggingMarker = ref<boolean>(false);
const draggedCornerName = ref<string | null>(null);
const hoveredCornerName = ref<string | null>(null);

// Magnifier Loupe state
const showMagnifier = ref<boolean>(false);
const mouseViewPos = ref<{ viewX: number; viewY: number } | null>(null);
const mouseImgPos = ref<{ x: number; y: number } | null>(null);
const relativeLoupeZoom = ref<number>(3); // 2x, 3x, 4x relative magnification boost over canvas scale

// Calibration progress tracking
const placedCorners = ref<Set<string>>(new Set());

const visibleCornerNames = computed<readonly string[]>(() => {
  if (ringFilter.value === 'outside') return OUTSIDE_CORNER_NAMES;
  if (ringFilter.value === 'treble') return TREBLE_CORNER_NAMES;
  return ALL_CORNER_NAMES;
});

const visibleCorners = computed<Corner[]>(() => {
  const allowed = new Set(visibleCornerNames.value);
  return corners.value.filter((c) => allowed.has(c.name));
});

function setRingFilter(mode: 'outside' | 'treble' | 'all') {
  ringFilter.value = mode;
  const names = visibleCornerNames.value;
  if (!names.includes(activeCorner.value)) {
    if (mode === 'treble' && activeCorner.value.startsWith('outside')) {
      activeCorner.value = activeCorner.value.replace('outside', 'treble');
    } else if (mode === 'outside' && activeCorner.value.startsWith('treble')) {
      activeCorner.value = activeCorner.value.replace('treble', 'outside');
    } else {
      activeCorner.value = names[0];
    }
  }
}

// Projected Calibration Wireframe state
const currentWireframe = ref<CalibrationWireframe | null>(null);
let wireframeDebounceTimer: ReturnType<typeof setTimeout> | null = null;

function getPlacedCornerList(): Corner[] {
  return corners.value.filter((c) => placedCorners.value.has(c.name));
}

async function fetchWireframe() {
  try {
    const res = await trebleClient.getCalibrationWireframe({
      cam_id: selectedCam.value,
      corners: getPlacedCornerList(),
    });
    currentWireframe.value = res;
    renderCanvas();
  } catch (err) {
    console.warn('Failed to fetch calibration wireframe', err);
  }
}

function scheduleWireframeUpdate(immediate = false) {
  if (wireframeDebounceTimer) {
    clearTimeout(wireframeDebounceTimer);
    wireframeDebounceTimer = null;
  }
  if (immediate) {
    fetchWireframe();
  } else {
    wireframeDebounceTimer = setTimeout(() => {
      fetchWireframe();
    }, 150);
  }
}

// Shortcuts Modal state
const showShortcutsModal = ref<boolean>(false);

// Drag tracking variables for pan
let dragStartX = 0;
let dragStartY = 0;
let initialOffsetX = 0;
let initialOffsetY = 0;
let hasDragged = false;

// Computed progress metrics
const calibratedCount = computed(() =>
  visibleCornerNames.value.filter((name) => placedCorners.value.has(name)).length
);
const totalCorners = computed(() => visibleCornerNames.value.length);
const progressPercent = computed(() =>
  totalCorners.value > 0 ? Math.round((calibratedCount.value / totalCorners.value) * 100) : 0
);
const activeIndex = computed(() => {
  const idx = visibleCornerNames.value.indexOf(activeCorner.value);
  return idx >= 0 ? idx + 1 : 1;
});

function buildCompleteCornersList(existing: Corner[]): Corner[] {
  const map = new Map<string, Corner>();
  for (const c of existing) {
    map.set(c.name, c);
  }
  return ALL_CORNER_NAMES.map((name) => {
    const found = map.get(name);
    return found
      ? { name, image_coord: { x: found.image_coord?.x ?? 320, y: found.image_coord?.y ?? 240 } }
      : { name, image_coord: { x: 320, y: 240 } };
  });
}

function markCornerPlaced(cornerName: string) {
  if (!placedCorners.value.has(cornerName)) {
    const updated = new Set(placedCorners.value);
    updated.add(cornerName);
    placedCorners.value = updated;
  }
}

async function handleAutoDetect() {
  autoDetecting.value = true;
  message.value = null;
  try {
    const detectedCfg = await trebleClient.autoDetectCorners(selectedCam.value);
    if (detectedCfg && detectedCfg.corners && detectedCfg.corners.length > 0) {
      corners.value = buildCompleteCornersList(detectedCfg.corners);
      const updatedPlaced = new Set(placedCorners.value);
      let hasTreble = false;
      for (const c of detectedCfg.corners) {
        updatedPlaced.add(c.name);
        if (c.name.startsWith('treble')) {
          hasTreble = true;
        }
      }
      placedCorners.value = updatedPlaced;
      if (hasTreble) {
        ringFilter.value = 'all';
      }
      message.value = `Auto-detected ${detectedCfg.corners.length} corners`;
      scheduleWireframeUpdate(true);
    } else {
      message.value = 'Could not auto-detect corners on current frame';
    }
  } catch (err) {
    console.warn('Auto-detect corners failed', err);
    message.value = 'Auto-detection failed';
  } finally {
    autoDetecting.value = false;
  }
}

function rotateCornerLabels(steps: number) {
  const coordMap = new Map<string, { x: number; y: number }>();
  for (const c of corners.value) {
    coordMap.set(c.name, {
      x: c.image_coord?.x ?? 320,
      y: c.image_coord?.y ?? 240,
    });
  }
  const oldPlaced = placedCorners.value;
  const newPlaced = new Set<string>();
  const n = OUTSIDE_CORNER_NAMES.length;

  const updatedCorners: Corner[] = [];
  for (const ring of [OUTSIDE_CORNER_NAMES, TREBLE_CORNER_NAMES]) {
    for (let i = 0; i < n; i++) {
      const srcIdx = ((i + steps) % n + n) % n;
      const srcName = ring[srcIdx];
      const dstName = ring[i];
      const coord = coordMap.get(srcName) || { x: 320, y: 240 };
      updatedCorners.push({
        name: dstName,
        image_coord: { x: coord.x, y: coord.y },
      });
      if (oldPlaced.has(srcName)) {
        newPlaced.add(dstName);
      }
    }
  }
  corners.value = updatedCorners;
  placedCorners.value = newPlaced;
  scheduleWireframeUpdate(true);
  renderCanvas();
}

async function loadCameraData(camId: string) {
  try {
    const config = await trebleClient.getBoardConfig();
    const camCfg = config.camera_configs.find((c) => c.cam_id === camId);
    if (camCfg && camCfg.corners.length > 0) {
      corners.value = buildCompleteCornersList(camCfg.corners);
      placedCorners.value = new Set(camCfg.corners.map((c) => c.name));
      if (camCfg.corners.some((c) => c.name.startsWith('treble'))) {
        ringFilter.value = 'all';
      }
    } else {
      corners.value = buildCompleteCornersList([]);
      placedCorners.value = new Set();
    }
    scheduleWireframeUpdate(true);

    const imgData = await trebleClient.getCameraPicture(camId);
    const dataUrl = imageToDataUrl(imgData.image);
    imageSrc.value = dataUrl;

    if (dataUrl) {
      const img = new Image();
      img.onload = () => {
        currentImg.value = img;
        canvasWidth.value = img.naturalWidth || 640;
        canvasHeight.value = img.naturalHeight || 480;
        renderCanvas();
      };
      img.onerror = () => {
        currentImg.value = null;
        canvasWidth.value = 640;
        canvasHeight.value = 480;
        renderCanvas();
      };
      img.src = dataUrl;
    } else {
      currentImg.value = null;
      canvasWidth.value = 640;
      canvasHeight.value = 480;
      renderCanvas();
    }
  } catch (e) {
    console.warn('Failed to load camera calibration data', e);
    currentImg.value = null;
    canvasWidth.value = 640;
    canvasHeight.value = 480;
    renderCanvas();
  }
}

function selectNextCorner() {
  const list = visibleCornerNames.value;
  const idx = list.indexOf(activeCorner.value);
  if (idx >= 0) {
    activeCorner.value = list[(idx + 1) % list.length];
  } else if (list.length > 0) {
    activeCorner.value = list[0];
  }
}

function selectPrevCorner() {
  const list = visibleCornerNames.value;
  const idx = list.indexOf(activeCorner.value);
  if (idx >= 0) {
    activeCorner.value = list[(idx - 1 + list.length) % list.length];
  } else if (list.length > 0) {
    activeCorner.value = list[0];
  }
}

function findCornerAt(imgX: number, imgY: number): Corner | null {
  // Hit threshold in image coordinates (~16 view pixels)
  const hitRadiusImage = Math.max(8, 16 / scale.value);
  let closest: Corner | null = null;
  let minDistance = hitRadiusImage;

  for (const c of visibleCorners.value) {
    const cx = c.image_coord?.x ?? 0;
    const cy = c.image_coord?.y ?? 0;
    const dist = Math.hypot(cx - imgX, cy - imgY);
    if (dist <= minDistance) {
      minDistance = dist;
      closest = c;
    }
  }
  return closest;
}


function updateCornerCoord(cornerName: string, axis: 'x' | 'y', rawVal: string) {
  const val = Number(rawVal);
  if (isNaN(val)) return;
  const maxLimit = axis === 'x' ? canvasWidth.value : canvasHeight.value;
  const clamped = Math.max(0, Math.min(maxLimit, Math.round(val)));

  corners.value = corners.value.map((c) => {
    if (c.name !== cornerName) return c;
    return {
      ...c,
      image_coord: {
        x: axis === 'x' ? clamped : (c.image_coord?.x ?? 0),
        y: axis === 'y' ? clamped : (c.image_coord?.y ?? 0),
      },
    };
  });
  markCornerPlaced(cornerName);
  scheduleWireframeUpdate(false);
}

function drawWireframe(ctx: CanvasRenderingContext2D) {
  if (corners.value.length === 0) return;

  const s = scale.value;
  const strokeW = Math.max(1, 2 / s);
  const wf = currentWireframe.value;

  if (wf && wf.valid) {
    // 1. 10 Diametrical radial lines connecting opposite endpoints through center
    if (wf.radial_lines && wf.radial_lines.length > 0) {
      ctx.save();
      ctx.strokeStyle = 'rgba(0, 242, 254, 0.45)';
      ctx.lineWidth = Math.max(0.75, 1.25 / s);
      ctx.shadowColor = '#00F2FE';
      ctx.shadowBlur = 4 / Math.sqrt(s);
      for (const line of wf.radial_lines) {
        if (line.a && line.b) {
          ctx.beginPath();
          ctx.moveTo(line.a.x, line.a.y);
          ctx.lineTo(line.b.x, line.b.y);
          ctx.stroke();
        }
      }
      ctx.restore();
    }

    // 2. Projected outer double ellipse ring
    if (wf.outer_ring && wf.outer_ring.length > 1) {
      ctx.save();
      ctx.beginPath();
      ctx.moveTo(wf.outer_ring[0].x, wf.outer_ring[0].y);
      for (let i = 1; i < wf.outer_ring.length; i++) {
        ctx.lineTo(wf.outer_ring[i].x, wf.outer_ring[i].y);
      }
      ctx.closePath();

      // Board fill
      ctx.fillStyle = 'rgba(0, 242, 254, 0.05)';
      ctx.fill();

      // Outer ellipse stroke
      ctx.shadowColor = '#00F2FE';
      ctx.shadowBlur = 8 / Math.sqrt(s);
      ctx.strokeStyle = '#00F2FE';
      ctx.lineWidth = strokeW;
      ctx.stroke();
      ctx.restore();
    }

    // 3. Treble ring (emerald outer & inner boundary strokes + subtle emerald band fill)
    if (
      wf.treble_outer_ring && wf.treble_outer_ring.length > 1 &&
      wf.treble_inner_ring && wf.treble_inner_ring.length > 1
    ) {
      ctx.save();

      // Semi-transparent emerald band fill between outer and inner treble circles
      ctx.beginPath();
      ctx.moveTo(wf.treble_outer_ring[0].x, wf.treble_outer_ring[0].y);
      for (let i = 1; i < wf.treble_outer_ring.length; i++) {
        ctx.lineTo(wf.treble_outer_ring[i].x, wf.treble_outer_ring[i].y);
      }
      ctx.closePath();
      for (let i = wf.treble_inner_ring.length - 1; i >= 0; i--) {
        ctx.lineTo(wf.treble_inner_ring[i].x, wf.treble_inner_ring[i].y);
      }
      ctx.closePath();
      ctx.fillStyle = 'rgba(16, 185, 129, 0.12)';
      ctx.fill('evenodd');

      // Treble outer boundary stroke
      ctx.beginPath();
      ctx.moveTo(wf.treble_outer_ring[0].x, wf.treble_outer_ring[0].y);
      for (let i = 1; i < wf.treble_outer_ring.length; i++) {
        ctx.lineTo(wf.treble_outer_ring[i].x, wf.treble_outer_ring[i].y);
      }
      ctx.closePath();
      ctx.shadowColor = '#10B981';
      ctx.shadowBlur = 6 / Math.sqrt(s);
      ctx.strokeStyle = '#10B981';
      ctx.lineWidth = Math.max(1, 1.5 / s);
      ctx.stroke();

      // Treble inner boundary stroke
      ctx.beginPath();
      ctx.moveTo(wf.treble_inner_ring[0].x, wf.treble_inner_ring[0].y);
      for (let i = 1; i < wf.treble_inner_ring.length; i++) {
        ctx.lineTo(wf.treble_inner_ring[i].x, wf.treble_inner_ring[i].y);
      }
      ctx.closePath();
      ctx.shadowColor = '#10B981';
      ctx.shadowBlur = 6 / Math.sqrt(s);
      ctx.strokeStyle = '#10B981';
      ctx.lineWidth = Math.max(1, 1.5 / s);
      ctx.stroke();

      ctx.restore();
    }
    return;
  }

  // Graceful fallback: polygon connecting placed corners when wireframe not yet valid
  const points: { x: number; y: number }[] = [];
  for (const name of CORNER_NAMES) {
    const c = corners.value.find((item) => item.name === name);
    if (c && c.image_coord && placedCorners.value.has(name)) {
      points.push({ x: c.image_coord.x, y: c.image_coord.y });
    }
  }

  if (points.length < 2) return;

  ctx.save();
  ctx.beginPath();
  ctx.moveTo(points[0].x, points[0].y);
  for (let i = 1; i < points.length; i++) {
    ctx.lineTo(points[i].x, points[i].y);
  }
  ctx.closePath();

  ctx.fillStyle = 'rgba(0, 242, 254, 0.08)';
  ctx.fill();

  ctx.shadowColor = '#00F2FE';
  ctx.shadowBlur = 8 / Math.sqrt(s);
  ctx.strokeStyle = '#00F2FE';
  ctx.lineWidth = strokeW;
  ctx.stroke();

  ctx.restore();
}

function drawMarkers(ctx: CanvasRenderingContext2D) {
  const s = scale.value;
  const activeRadius = Math.max(4, 9 / Math.sqrt(s));
  const placedRadius = Math.max(3, 6 / Math.sqrt(s));
  const unplacedRadius = Math.max(2, 5 / Math.sqrt(s));
  const outerRadius = Math.max(6, 15 / Math.sqrt(s));
  const strokeWidth = Math.max(1, 2 / s);
  const fontSize = Math.max(8, Math.min(14, 10 / Math.sqrt(s)));

  visibleCorners.value.forEach((c) => {
    const isActive = c.name === activeCorner.value;
    const isPlaced = placedCorners.value.has(c.name);
    const isHovered = c.name === hoveredCornerName.value;
    const isDragged = c.name === draggedCornerName.value;
    const x = c.image_coord?.x ?? 0;
    const y = c.image_coord?.y ?? 0;

    const r = isActive ? activeRadius : (isPlaced ? placedRadius : unplacedRadius);

    // Hover or drag highlight aura
    if (isHovered || isDragged) {
      ctx.beginPath();
      ctx.arc(x, y, outerRadius + 4 / Math.sqrt(s), 0, Math.PI * 2);
      ctx.fillStyle = isActive ? 'rgba(0, 242, 254, 0.3)' : (isPlaced ? 'rgba(16, 185, 129, 0.3)' : 'rgba(245, 158, 11, 0.3)');
      ctx.fill();
    }

    // Active corner outer glowing ring
    if (isActive) {
      ctx.save();
      ctx.beginPath();
      ctx.arc(x, y, outerRadius, 0, Math.PI * 2);
      ctx.shadowColor = '#00F2FE';
      ctx.shadowBlur = 10 / Math.sqrt(s);
      ctx.strokeStyle = '#00F2FE';
      ctx.lineWidth = strokeWidth * 1.5;
      ctx.stroke();
      ctx.restore();
    }

    // Main marker circle
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fillStyle = isActive ? '#00F2FE' : (isPlaced ? '#10B981' : '#F59E0B');
    ctx.fill();
    ctx.lineWidth = strokeWidth;
    ctx.strokeStyle = '#FFFFFF';
    ctx.stroke();

    // Marker label text
    ctx.fillStyle = isActive ? '#00F2FE' : (isPlaced ? '#ECFDF5' : '#FCD34D');
    ctx.font = `${isActive ? 'bold ' : ''}${fontSize}px JetBrains Mono, monospace`;
    const shortLabel = c.name.startsWith('treble')
      ? `T${c.name.replace('treble', '')}`
      : c.name.replace('outside', '');
    ctx.fillText(shortLabel, x + (r + 4), y + (fontSize / 3));
  });
}

function drawMagnifierLoupe(ctx: CanvasRenderingContext2D) {
  if (!showMagnifier.value || !mouseViewPos.value || !mouseImgPos.value) return;

  const cx = mouseViewPos.value.viewX;
  const cy = mouseViewPos.value.viewY;
  const imgX = mouseImgPos.value.x;
  const imgY = mouseImgPos.value.y;

  const radius = 65; // Viewport pixel radius for loupe ring
  const totalLoupeZoom = scale.value * relativeLoupeZoom.value;
  const sampleSize = (radius * 2) / totalLoupeZoom; // Image region sampled in image pixels

  // Outer glow shadow ring
  ctx.save();
  ctx.beginPath();
  ctx.arc(cx, cy, radius + 2, 0, Math.PI * 2);
  ctx.shadowColor = 'rgba(0, 242, 254, 0.5)';
  ctx.shadowBlur = 12;
  ctx.fillStyle = 'rgba(15, 23, 42, 0.8)';
  ctx.fill();
  ctx.restore();

  // Circular clip for loupe lens content
  ctx.save();
  ctx.beginPath();
  ctx.arc(cx, cy, radius, 0, Math.PI * 2);
  ctx.clip();

  // Background fill
  ctx.fillStyle = '#0F1319';
  ctx.fillRect(cx - radius, cy - radius, radius * 2, radius * 2);

  if (currentImg.value) {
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
  } else {
    // Grid pattern fallback inside loupe
    ctx.strokeStyle = '#262E3E';
    ctx.lineWidth = 1;
    for (let x = -radius; x <= radius; x += 10) {
      ctx.beginPath(); ctx.moveTo(cx + x, cy - radius); ctx.lineTo(cx + x, cy + radius); ctx.stroke();
    }
    for (let y = -radius; y <= radius; y += 10) {
      ctx.beginPath(); ctx.moveTo(cx - radius, cy + y); ctx.lineTo(cx + radius, cy + y); ctx.stroke();
    }
  }

  // Helper to convert image coords to loupe viewport coords
  const toLoupe = (imgPtX: number, imgPtY: number) => ({
    x: cx + ((imgPtX - imgX) / (sampleSize / 2)) * radius,
    y: cy + ((imgPtY - imgY) / (sampleSize / 2)) * radius,
  });

  const wf = currentWireframe.value;
  if (wf && wf.valid) {
    // 1. Radial lines in loupe
    if (wf.radial_lines) {
      ctx.save();
      ctx.strokeStyle = 'rgba(0, 242, 254, 0.55)';
      ctx.lineWidth = 1.5;
      for (const line of wf.radial_lines) {
        if (line.a && line.b) {
          const p1 = toLoupe(line.a.x, line.a.y);
          const p2 = toLoupe(line.b.x, line.b.y);
          ctx.beginPath();
          ctx.moveTo(p1.x, p1.y);
          ctx.lineTo(p2.x, p2.y);
          ctx.stroke();
        }
      }
      ctx.restore();
    }

    // 2. Outer ellipse ring in loupe
    if (wf.outer_ring && wf.outer_ring.length > 1) {
      ctx.save();
      ctx.beginPath();
      const p0 = toLoupe(wf.outer_ring[0].x, wf.outer_ring[0].y);
      ctx.moveTo(p0.x, p0.y);
      for (let i = 1; i < wf.outer_ring.length; i++) {
        const p = toLoupe(wf.outer_ring[i].x, wf.outer_ring[i].y);
        ctx.lineTo(p.x, p.y);
      }
      ctx.closePath();
      ctx.fillStyle = 'rgba(0, 242, 254, 0.08)';
      ctx.fill();
      ctx.strokeStyle = '#00F2FE';
      ctx.lineWidth = 2;
      ctx.shadowColor = '#00F2FE';
      ctx.shadowBlur = 4;
      ctx.stroke();
      ctx.restore();
    }

    // 3. Treble ring in loupe
    if (
      wf.treble_outer_ring && wf.treble_outer_ring.length > 1 &&
      wf.treble_inner_ring && wf.treble_inner_ring.length > 1
    ) {
      ctx.save();
      const out0 = toLoupe(wf.treble_outer_ring[0].x, wf.treble_outer_ring[0].y);
      ctx.beginPath();
      ctx.moveTo(out0.x, out0.y);
      for (let i = 1; i < wf.treble_outer_ring.length; i++) {
        const p = toLoupe(wf.treble_outer_ring[i].x, wf.treble_outer_ring[i].y);
        ctx.lineTo(p.x, p.y);
      }
      ctx.closePath();
      for (let i = wf.treble_inner_ring.length - 1; i >= 0; i--) {
        const p = toLoupe(wf.treble_inner_ring[i].x, wf.treble_inner_ring[i].y);
        ctx.lineTo(p.x, p.y);
      }
      ctx.closePath();
      ctx.fillStyle = 'rgba(16, 185, 129, 0.15)';
      ctx.fill('evenodd');

      // Treble outer stroke
      ctx.beginPath();
      ctx.moveTo(out0.x, out0.y);
      for (let i = 1; i < wf.treble_outer_ring.length; i++) {
        const p = toLoupe(wf.treble_outer_ring[i].x, wf.treble_outer_ring[i].y);
        ctx.lineTo(p.x, p.y);
      }
      ctx.closePath();
      ctx.strokeStyle = '#10B981';
      ctx.lineWidth = 1.8;
      ctx.stroke();

      // Treble inner stroke
      const in0 = toLoupe(wf.treble_inner_ring[0].x, wf.treble_inner_ring[0].y);
      ctx.beginPath();
      ctx.moveTo(in0.x, in0.y);
      for (let i = 1; i < wf.treble_inner_ring.length; i++) {
        const p = toLoupe(wf.treble_inner_ring[i].x, wf.treble_inner_ring[i].y);
        ctx.lineTo(p.x, p.y);
      }
      ctx.closePath();
      ctx.strokeStyle = '#10B981';
      ctx.lineWidth = 1.8;
      ctx.stroke();

      ctx.restore();
    }
  } else {
    // Fallback: straight lines connecting placed corners inside loupe
    const loupePoints: { x: number; y: number }[] = [];
    for (const name of OUTSIDE_CORNER_NAMES) {
      const c = corners.value.find((item) => item.name === name);
      if (c && c.image_coord && placedCorners.value.has(name)) {
        const dxImg = c.image_coord.x - imgX;
        const dyImg = c.image_coord.y - imgY;
        const loupeMarkerX = cx + (dxImg / (sampleSize / 2)) * radius;
        const loupeMarkerY = cy + (dyImg / (sampleSize / 2)) * radius;
        loupePoints.push({ x: loupeMarkerX, y: loupeMarkerY });
      }
    }

    if (loupePoints.length >= 2) {
      ctx.save();
      ctx.beginPath();
      ctx.moveTo(loupePoints[0].x, loupePoints[0].y);
      for (let i = 1; i < loupePoints.length; i++) {
        ctx.lineTo(loupePoints[i].x, loupePoints[i].y);
      }
      ctx.closePath();
      ctx.fillStyle = 'rgba(0, 242, 254, 0.12)';
      ctx.fill();
      ctx.strokeStyle = '#00F2FE';
      ctx.lineWidth = 2;
      ctx.shadowColor = '#00F2FE';
      ctx.shadowBlur = 6;
      ctx.stroke();
      ctx.restore();
    }
  }

  // Draw markers falling within sample box inside magnified loupe
  visibleCorners.value.forEach((c) => {
    const cornerX = c.image_coord?.x ?? 0;
    const cornerY = c.image_coord?.y ?? 0;
    const dxImg = cornerX - imgX;
    const dyImg = cornerY - imgY;

    if (Math.abs(dxImg) <= sampleSize / 2 && Math.abs(dyImg) <= sampleSize / 2) {
      const loupeMarkerX = cx + (dxImg / (sampleSize / 2)) * radius;
      const loupeMarkerY = cy + (dyImg / (sampleSize / 2)) * radius;
      const isActive = c.name === activeCorner.value;
      const isPlaced = placedCorners.value.has(c.name);

      ctx.beginPath();
      ctx.arc(loupeMarkerX, loupeMarkerY, isActive ? 6 : 4, 0, Math.PI * 2);
      ctx.fillStyle = isActive ? '#00F2FE' : (isPlaced ? '#10B981' : '#F59E0B');
      ctx.fill();
      ctx.lineWidth = 1.5;
      ctx.strokeStyle = '#FFFFFF';
      ctx.stroke();
    }
  });

  // Precision high-contrast crosshairs at exact center
  ctx.lineWidth = 2;
  ctx.strokeStyle = 'rgba(0, 0, 0, 0.8)';
  ctx.beginPath();
  ctx.moveTo(cx - radius, cy); ctx.lineTo(cx + radius, cy);
  ctx.moveTo(cx, cy - radius); ctx.lineTo(cx, cy + radius);
  ctx.stroke();

  ctx.lineWidth = 1;
  ctx.strokeStyle = '#00F2FE';
  ctx.beginPath();
  ctx.moveTo(cx - radius, cy); ctx.lineTo(cx - 4, cy);
  ctx.moveTo(cx + 4, cy); ctx.lineTo(cx + radius, cy);
  ctx.moveTo(cx, cy - radius); ctx.lineTo(cx, cy - 4);
  ctx.moveTo(cx, cy + 4); ctx.lineTo(cx, cy + radius);
  ctx.stroke();

  // Center target dot
  ctx.beginPath();
  ctx.arc(cx, cy, 2, 0, Math.PI * 2);
  ctx.fillStyle = '#00F2FE';
  ctx.fill();
  ctx.strokeStyle = '#FFFFFF';
  ctx.lineWidth = 0.8;
  ctx.stroke();

  ctx.restore(); // Restore clip

  // Loupe ring border overlays
  ctx.beginPath();
  ctx.arc(cx, cy, radius, 0, Math.PI * 2);
  ctx.lineWidth = 2.5;
  ctx.strokeStyle = '#00F2FE';
  ctx.stroke();

  ctx.beginPath();
  ctx.arc(cx, cy, radius - 2, 0, Math.PI * 2);
  ctx.lineWidth = 1;
  ctx.strokeStyle = 'rgba(255, 255, 255, 0.6)';
  ctx.stroke();

  // Coordinate badge at bottom of loupe
  const zoomText = totalLoupeZoom < 10 ? totalLoupeZoom.toFixed(1) : Math.round(totalLoupeZoom);
  const badgeText = `X: ${Math.round(imgX)} Y: ${Math.round(imgY)} (${zoomText}x)`;
  ctx.font = 'bold 11px JetBrains Mono, monospace';
  const textWidth = ctx.measureText(badgeText).width;
  const badgeW = textWidth + 14;
  const badgeH = 18;
  const badgeX = cx - badgeW / 2;
  const badgeY = cy + radius - 22;

  ctx.fillStyle = 'rgba(15, 23, 42, 0.9)';
  ctx.beginPath();
  if (typeof ctx.roundRect === 'function') {
    ctx.roundRect(badgeX, badgeY, badgeW, badgeH, 9);
  } else {
    ctx.rect(badgeX, badgeY, badgeW, badgeH);
  }
  ctx.fill();
  ctx.strokeStyle = 'rgba(0, 242, 254, 0.6)';
  ctx.lineWidth = 1;
  ctx.stroke();

  ctx.fillStyle = '#00F2FE';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText(badgeText, cx, badgeY + badgeH / 2);
}

function renderCanvas() {
  const canvas = canvasRef.value;
  if (!canvas) return;
  const ctx = canvas.getContext('2d');
  if (!ctx) return;

  ctx.clearRect(0, 0, canvas.width, canvas.height);

  ctx.save();
  ctx.translate(offsetX.value, offsetY.value);
  ctx.scale(scale.value, scale.value);

  if (currentImg.value) {
    ctx.drawImage(currentImg.value, 0, 0, canvas.width, canvas.height);
  } else {
    ctx.fillStyle = '#0F1319';
    ctx.fillRect(0, 0, canvas.width, canvas.height);

    ctx.strokeStyle = '#262E3E';
    ctx.lineWidth = 1;
    for (let x = 0; x < canvas.width; x += 40) {
      ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, canvas.height); ctx.stroke();
    }
    for (let y = 0; y < canvas.height; y += 40) {
      ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(canvas.width, y); ctx.stroke();
    }

    ctx.fillStyle = '#6B7280';
    ctx.font = '14px Inter, sans-serif';
    ctx.fillText(`Camera ${selectedCam.value} Feed (Click canvas to position marker)`, 20, 30);
  }

  // Draw Polygon Wireframe Overlay first
  drawWireframe(ctx);

  // Draw Corner Markers over Wireframe
  drawMarkers(ctx);

  ctx.restore();

  // Floating Magnifier Loupe Layer
  drawMagnifierLoupe(ctx);
}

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
  const imgX = (viewX - offsetX.value) / scale.value;
  const imgY = (viewY - offsetY.value) / scale.value;
  return { x: imgX, y: imgY };
}

function mouseEventToImageCoords(e: MouseEvent): { x: number; y: number } | null {
  const coords = getCanvasCoordinates(e);
  if (!coords) return null;
  return viewportToImageCoords(coords.viewX, coords.viewY);
}

function handleWheel(e: WheelEvent) {
  e.preventDefault();
  const coords = getCanvasCoordinates(e);
  if (!coords) return;

  const zoomFactor = e.deltaY < 0 ? 1.15 : 1 / 1.15;
  const minScale = 0.25;
  const maxScale = 10.0;
  const newScale = Math.max(minScale, Math.min(maxScale, scale.value * zoomFactor));

  if (newScale === scale.value) return;

  const imgX = (coords.viewX - offsetX.value) / scale.value;
  const imgY = (coords.viewY - offsetY.value) / scale.value;

  offsetX.value = coords.viewX - imgX * newScale;
  offsetY.value = coords.viewY - imgY * newScale;
  scale.value = newScale;
}

function resetView() {
  scale.value = 1;
  offsetX.value = 0;
  offsetY.value = 0;
  panMode.value = false;
}

function setPresetZoom(targetScale: number) {
  const canvas = canvasRef.value;
  if (!canvas) return;
  if (targetScale === 1) {
    resetView();
    return;
  }
  const centerX = canvas.width / 2;
  const centerY = canvas.height / 2;
  const imgX = (centerX - offsetX.value) / scale.value;
  const imgY = (centerY - offsetY.value) / scale.value;

  scale.value = targetScale;
  offsetX.value = centerX - imgX * targetScale;
  offsetY.value = centerY - imgY * targetScale;
}

function zoomIn() {
  setPresetZoom(Math.min(10, scale.value * 1.25));
}

function zoomOut() {
  setPresetZoom(Math.max(0.25, scale.value / 1.25));
}

function onPointerDown(e: PointerEvent) {
  const canvas = canvasRef.value;
  if (!canvas) return;

  const isMiddleClick = e.button === 1;
  const isPanClick = e.button === 0 && (panMode.value || isSpacePressed.value);

  const coords = mouseEventToImageCoords(e);

  if (isMiddleClick || isPanClick) {
    isPanning.value = true;
    hasDragged = false;
    dragStartX = e.clientX;
    dragStartY = e.clientY;
    initialOffsetX = offsetX.value;
    initialOffsetY = offsetY.value;
    (e.target as HTMLElement).setPointerCapture(e.pointerId);
    return;
  }

  if (e.button === 0 && coords) {
    const hitCorner = findCornerAt(coords.x, coords.y);
    if (hitCorner) {
      isDraggingMarker.value = true;
      draggedCornerName.value = hitCorner.name;
      activeCorner.value = hitCorner.name;
      hasDragged = false;
      (e.target as HTMLElement).setPointerCapture(e.pointerId);
    }
  }
}

function onPointerMove(e: PointerEvent) {
  const canvas = canvasRef.value;
  if (!canvas) return;

  const coordsView = getCanvasCoordinates(e);
  if (coordsView) {
    mouseViewPos.value = coordsView;
    const coordsImg = viewportToImageCoords(coordsView.viewX, coordsView.viewY);
    mouseImgPos.value = coordsImg;
    showMagnifier.value = true;

    if (isDraggingMarker.value && draggedCornerName.value) {
      hasDragged = true;
      const x = Math.max(0, Math.min(canvasWidth.value, Math.round(coordsImg.x)));
      const y = Math.max(0, Math.min(canvasHeight.value, Math.round(coordsImg.y)));

      corners.value = corners.value.map((c) =>
        c.name === draggedCornerName.value ? { ...c, image_coord: { x, y } } : c
      );
      scheduleWireframeUpdate(false);
      renderCanvas();
      return;
    }

    if (isPanning.value) {
      const dxCss = e.clientX - dragStartX;
      const dyCss = e.clientY - dragStartY;

      if (Math.abs(dxCss) > 3 || Math.abs(dyCss) > 3) {
        hasDragged = true;
      }

      const rect = canvas.getBoundingClientRect();
      if (rect.width > 0 && rect.height > 0) {
        const scaleX = canvas.width / rect.width;
        const scaleY = canvas.height / rect.height;

        offsetX.value = initialOffsetX + dxCss * scaleX;
        offsetY.value = initialOffsetY + dyCss * scaleY;
      }
      renderCanvas();
      return;
    }

    const hoverHit = findCornerAt(coordsImg.x, coordsImg.y);
    hoveredCornerName.value = hoverHit ? hoverHit.name : null;
    renderCanvas();
  }
}

function onPointerUp(e: PointerEvent) {
  if (isDraggingMarker.value) {
    isDraggingMarker.value = false;
    draggedCornerName.value = null;
    try {
      (e.target as HTMLElement).releasePointerCapture(e.pointerId);
    } catch (_) {}
    scheduleWireframeUpdate(true);
    renderCanvas();
    return;
  }

  if (isPanning.value) {
    isPanning.value = false;
    try {
      (e.target as HTMLElement).releasePointerCapture(e.pointerId);
    } catch (_) {}
    renderCanvas();
    return;
  }

  if (e.button === 0 && !panMode.value && !isSpacePressed.value && !hasDragged) {
    const coords = mouseEventToImageCoords(e);
    if (coords) {
      const x = Math.max(0, Math.min(canvasWidth.value, Math.round(coords.x)));
      const y = Math.max(0, Math.min(canvasHeight.value, Math.round(coords.y)));

      const currentCorner = activeCorner.value;
      corners.value = corners.value.map((c) =>
        c.name === currentCorner ? { ...c, image_coord: { x, y } } : c
      );
      markCornerPlaced(currentCorner);
      scheduleWireframeUpdate(true);

      const list = visibleCornerNames.value;
      const idx = list.indexOf(currentCorner as any);
      if (idx >= 0) {
        const nextIdx = (idx + 1) % list.length;
        activeCorner.value = list[nextIdx];
      }
    }
  }
}

function onPointerLeave() {
  showMagnifier.value = false;
  hoveredCornerName.value = null;
  renderCanvas();
}

function handleKeyDown(e: KeyboardEvent) {
  const activeEl = document.activeElement;
  const isInput = activeEl && ['INPUT', 'TEXTAREA', 'SELECT'].includes(activeEl.tagName);

  if (e.key === 'Escape' && showShortcutsModal.value) {
    showShortcutsModal.value = false;
    return;
  }

  if (e.code === 'Space') {
    if (!isInput) {
      e.preventDefault();
      isSpacePressed.value = true;
    }
    return;
  }

  if (!isInput && ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'].includes(e.key)) {
    if (!activeCorner.value) return;
    const cornerIndex = corners.value.findIndex((c) => c.name === activeCorner.value);
    if (cornerIndex === -1) return;

    e.preventDefault();
    const step = e.shiftKey ? 10 : 1;
    let dx = 0;
    let dy = 0;

    if (e.key === 'ArrowUp') dy = -step;
    if (e.key === 'ArrowDown') dy = step;
    if (e.key === 'ArrowLeft') dx = -step;
    if (e.key === 'ArrowRight') dx = step;

    const currentCoord = corners.value[cornerIndex].image_coord || { x: 0, y: 0 };
    const newX = Math.max(0, Math.min(canvasWidth.value, currentCoord.x + dx));
    const newY = Math.max(0, Math.min(canvasHeight.value, currentCoord.y + dy));

    corners.value[cornerIndex] = {
      ...corners.value[cornerIndex],
      image_coord: { x: newX, y: newY },
    };
    markCornerPlaced(activeCorner.value);
    scheduleWireframeUpdate(false);
    renderCanvas();
  }
}

function handleKeyUp(e: KeyboardEvent) {
  if (e.code === 'Space') {
    isSpacePressed.value = false;
  }
}

onMounted(async () => {
  await loadCameraList();
  loadCameraData(selectedCam.value);
  window.addEventListener('keydown', handleKeyDown);
  window.addEventListener('keyup', handleKeyUp);
});

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeyDown);
  window.removeEventListener('keyup', handleKeyUp);
});

watch(selectedCam, (newCam) => {
  resetView();
  loadCameraData(newCam);
});

watch(ringFilter, () => {
  if (!visibleCornerNames.value.includes(activeCorner.value)) {
    activeCorner.value = visibleCornerNames.value[0];
  }
  renderCanvas();
});

watch([imageSrc, corners, activeCorner, scale, offsetX, offsetY, relativeLoupeZoom, placedCorners, currentWireframe], () => {
  renderCanvas();
}, { deep: true });

async function handleSave() {
  saving.value = true;
  message.value = null;

  const config: BoardConfig = {
    camera_configs: [
      {
        cam_id: selectedCam.value,
        corners: getPlacedCornerList(),
      },
    ],
  };

  const res = await trebleClient.setBoardConfig(config);
  saving.value = false;
  message.value = res.status_text || 'Configuration updated successfully!';
}
</script>

<template>
  <div class="flex flex-col gap-6 w-full relative">
    <!-- Camera Alignment Feed Panel -->
    <div class="bg-slate-900 border border-slate-800 rounded-2xl p-6 shadow-xl flex flex-col w-full">
      <!-- Header with Camera Switcher & Step Counter Badge -->
      <div class="flex flex-wrap items-center justify-between gap-3 mb-4 pb-3 border-b border-slate-800">
        <div class="flex items-center gap-3">
          <h3 class="text-lg font-bold text-slate-100 flex items-center gap-2">
            <Crosshair class="text-cyan-400" :size="20" />
            Camera Alignment Feed (Cam {{ selectedCam }})
          </h3>
          <!-- Step Counter / Progress Badge -->
          <div class="px-3 py-1 rounded-full bg-slate-800/90 border border-slate-700 flex items-center gap-2 text-xs font-semibold select-none">
            <span class="text-cyan-400 font-mono">{{ calibratedCount }} / {{ totalCorners }}</span>
            <span class="text-slate-400">corners calibrated</span>
            <div class="w-16 h-1.5 rounded-full bg-slate-950 overflow-hidden border border-slate-800">
              <div
                class="h-full bg-gradient-to-r from-cyan-400 to-emerald-400 transition-all duration-300"
                :style="{ width: `${progressPercent}%` }"
              ></div>
            </div>
          </div>
        </div>

        <div class="flex flex-wrap items-center gap-2">
          <!-- Auto-Detect Button -->
          <button
            class="px-3 py-1.5 rounded-lg bg-gradient-to-r from-cyan-500/20 to-emerald-500/20 hover:from-cyan-500/30 hover:to-emerald-500/30 text-cyan-300 border border-cyan-500/40 transition cursor-pointer text-xs font-bold flex items-center gap-1.5 disabled:opacity-50"
            :disabled="autoDetecting"
            @click="handleAutoDetect"
            title="Automatically detect Outer Double & Outer Treble corners using OpenCV"
          >
            <Wand2 :size="15" :class="{ 'animate-spin': autoDetecting }" />
            <span>{{ autoDetecting ? 'Detecting...' : 'Auto-Detect' }}</span>
          </button>

          <!-- Rotate Labels CCW / CW -->
          <div class="flex items-center bg-slate-800 rounded-lg border border-slate-700 overflow-hidden">
            <button
              class="px-2 py-1.5 hover:bg-slate-700 text-slate-300 hover:text-cyan-300 transition cursor-pointer text-xs font-semibold flex items-center gap-1"
              @click="rotateCornerLabels(-1)"
              title="Rotate corner labels 1 sector counter-clockwise"
            >
              <RotateCcw :size="14" />
              <span>Rotate CCW</span>
            </button>
            <div class="w-px h-4 bg-slate-700"></div>
            <button
              class="px-2 py-1.5 hover:bg-slate-700 text-slate-300 hover:text-cyan-300 transition cursor-pointer text-xs font-semibold flex items-center gap-1"
              @click="rotateCornerLabels(1)"
              title="Rotate corner labels 1 sector clockwise"
            >
              <span>Rotate CW</span>
              <RotateCw :size="14" />
            </button>
          </div>

          <!-- Shortcuts / Controls Modal Trigger -->
          <button
            class="px-2.5 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 hover:text-cyan-300 border border-slate-700 transition cursor-pointer text-xs font-semibold flex items-center gap-1.5"
            @click="showShortcutsModal = true"
            title="View Keyboard & Mouse Shortcuts"
          >
            <Keyboard :size="15" />
            <span>Shortcuts</span>
          </button>

          <!-- Camera Select -->
          <select
            v-model="selectedCam"
            class="px-3 py-1.5 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 border border-slate-700 focus:outline-none cursor-pointer"
          >
            <option v-for="cam in availableCameras" :key="cam.cam_id" :value="cam.cam_id">
              {{ cameraStatusById[cam.cam_id]?.calibration_suspect ? '⚠ ' : '' }}Camera {{ cam.cam_id }} {{ cam.dev_path ? `(${cam.dev_path})` : '' }}
            </option>
            <option v-if="availableCameras.length === 0" value="1-1.2">Camera 1-1.2</option>
            <option v-if="availableCameras.length === 0" value="1-1.3">Camera 1-1.3</option>
            <option v-if="availableCameras.length === 0" value="1-1.4">Camera 1-1.4</option>
            <option v-if="availableCameras.length === 0" value="1-1.5">Camera 1-1.5</option>
          </select>
          <button
            class="p-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 border border-slate-700 transition cursor-pointer"
            @click="loadCameraData(selectedCam)"
            title="Reload Feed"
          >
            <RefreshCw :size="16" />
          </button>
        </div>
      </div>

      <!-- Calibration Suspect Warning Banner -->
      <div
        v-if="selectedCamStatus?.calibration_suspect"
        class="mb-4 px-4 py-3 rounded-xl bg-amber-500/15 border border-amber-500/40 text-amber-200 text-xs flex items-center gap-2.5"
      >
        <AlertTriangle :size="16" class="text-amber-400 shrink-0" />
        <div class="flex-1">
          <span class="font-bold text-amber-300">Calibration Warning (Cam {{ selectedCam }}):</span>
          <span class="ml-1.5">{{ selectedCamStatus.calibration_warning || 'Repeated reprojection outliers detected.' }}</span>
        </div>
      </div>

      <!-- Quick Zoom, Loupe Boost & Pan Toolbar -->
      <div class="flex flex-wrap items-center justify-between gap-2 mb-3 px-2 py-1.5 bg-slate-950/60 rounded-xl border border-slate-800 text-xs">
        <div class="flex items-center gap-1">
          <button
            class="px-2.5 py-1 rounded-lg text-slate-300 hover:bg-slate-800 font-medium transition cursor-pointer"
            :class="{ 'bg-slate-800 text-cyan-400 font-bold': scale === 1 && offsetX === 0 && offsetY === 0 }"
            @click="resetView"
            title="Fit image to canvas"
          >
            Fit
          </button>
          <button
            class="px-2.5 py-1 rounded-lg text-slate-300 hover:bg-slate-800 font-medium transition cursor-pointer"
            :class="{ 'bg-slate-800 text-cyan-400 font-bold': scale === 1 }"
            @click="setPresetZoom(1)"
          >
            100%
          </button>
          <button
            class="px-2.5 py-1 rounded-lg text-slate-300 hover:bg-slate-800 font-medium transition cursor-pointer"
            :class="{ 'bg-slate-800 text-cyan-400 font-bold': scale === 2 }"
            @click="setPresetZoom(2)"
          >
            200%
          </button>
          <button
            class="px-2.5 py-1 rounded-lg text-slate-300 hover:bg-slate-800 font-medium transition cursor-pointer"
            :class="{ 'bg-slate-800 text-cyan-400 font-bold': scale === 4 }"
            @click="setPresetZoom(4)"
          >
            400%
          </button>
        </div>

        <div class="flex items-center gap-1.5 border-l border-r border-slate-800 px-2">
          <button
            class="p-1.5 rounded-lg text-slate-300 hover:bg-slate-800 transition cursor-pointer"
            @click="zoomOut"
            title="Zoom Out"
          >
            <ZoomOut :size="15" />
          </button>
          <span class="font-mono text-cyan-400 text-xs w-12 text-center select-none font-bold">
            {{ Math.round(scale * 100) }}%
          </span>
          <button
            class="p-1.5 rounded-lg text-slate-300 hover:bg-slate-800 transition cursor-pointer"
            @click="zoomIn"
            title="Zoom In"
          >
            <ZoomIn :size="15" />
          </button>
        </div>

        <!-- Relative Loupe Zoom Boost Selector -->
        <div class="flex items-center gap-1 border-r border-slate-800 pr-2">
          <span class="text-slate-400 font-medium text-[11px] pl-1 select-none">Loupe:</span>
          <button
            v-for="boost in [2, 3, 4]"
            :key="boost"
            class="px-2 py-0.5 rounded text-[11px] font-semibold transition cursor-pointer"
            :class="relativeLoupeZoom === boost ? 'bg-cyan-500/20 text-cyan-300 border border-cyan-500/50 font-bold' : 'text-slate-400 hover:bg-slate-800 hover:text-slate-200'"
            @click="relativeLoupeZoom = boost"
            :title="`Relative Loupe Magnification Boost (${boost}x relative boost; Total magnification: ${(scale * boost).toFixed(1)}x)`"
          >
            {{ boost }}x
          </button>
        </div>

        <div class="flex items-center gap-1">
          <button
            class="px-2.5 py-1 rounded-lg flex items-center gap-1.5 transition cursor-pointer"
            :class="panMode ? 'bg-cyan-500/20 text-cyan-300 border border-cyan-500/50 font-bold' : 'text-slate-300 hover:bg-slate-800'"
            @click="panMode = !panMode"
            title="Toggle Pan Mode (or hold Space / Middle-click)"
          >
            <Hand :size="14" />
            <span>Pan</span>
          </button>
          <button
            class="p-1.5 rounded-lg text-slate-400 hover:text-slate-200 hover:bg-slate-800 transition cursor-pointer"
            @click="resetView"
            title="Reset View"
          >
            <RotateCcw :size="15" />
          </button>
        </div>
      </div>

      <!-- Canvas Viewport with aspect ratio container -->
      <div class="flex justify-center items-center bg-black rounded-xl overflow-hidden border border-slate-800 relative w-full max-h-[70vh]">
        <canvas
          ref="canvasRef"
          :width="canvasWidth"
          :height="canvasHeight"
          :style="{ aspectRatio: `${canvasWidth} / ${canvasHeight}` }"
          class="w-full h-auto max-h-[70vh] block object-contain select-none"
          :class="{
            'cursor-grabbing': isPanning || isDraggingMarker,
            'cursor-grab': (panMode || isSpacePressed || hoveredCornerName) && !isPanning && !isDraggingMarker,
            'cursor-crosshair': !isPanning && !isDraggingMarker && !panMode && !isSpacePressed && !hoveredCornerName
          }"
          @pointerdown="onPointerDown"
          @pointermove="onPointerMove"
          @pointerup="onPointerUp"
          @pointerleave="onPointerLeave"
          @wheel.prevent="handleWheel"
        />
      </div>
    </div>

    <!-- Corner Point Markers Panel -->
    <div class="bg-slate-900 border border-slate-800 rounded-2xl p-6 shadow-xl flex flex-col w-full">
      <div class="flex flex-wrap items-center justify-between gap-3 mb-4 pb-3 border-b border-slate-800">
        <div>
          <div class="flex flex-wrap items-center gap-2">
            <h3 class="text-lg font-bold text-slate-100">Corner Point Markers</h3>
            <span class="px-2 py-0.5 rounded text-[11px] font-mono font-semibold bg-cyan-500/10 text-cyan-400 border border-cyan-500/30">
              Active: #{{ activeIndex }} {{ activeCorner }}
            </span>
            <!-- Ring Filter Pills -->
            <div class="flex items-center bg-slate-950 rounded-lg p-0.5 border border-slate-800 ml-1">
              <button
                class="px-2.5 py-1 rounded-md text-[11px] font-semibold transition cursor-pointer"
                :class="ringFilter === 'outside' ? 'bg-cyan-500/20 text-cyan-300 border border-cyan-500/40' : 'text-slate-400 hover:text-slate-200'"
                @click="ringFilter = 'outside'"
              >
                Outer Double (20)
              </button>
              <button
                class="px-2.5 py-1 rounded-md text-[11px] font-semibold transition cursor-pointer"
                :class="ringFilter === 'treble' ? 'bg-emerald-500/20 text-emerald-300 border border-emerald-500/40' : 'text-slate-400 hover:text-slate-200'"
                @click="ringFilter = 'treble'"
              >
                Outer Treble (20)
              </button>
              <button
                class="px-2.5 py-1 rounded-md text-[11px] font-semibold transition cursor-pointer"
                :class="ringFilter === 'all' ? 'bg-cyan-500/20 text-cyan-300 border border-cyan-500/40' : 'text-slate-400 hover:text-slate-200'"
                @click="ringFilter = 'all'"
              >
                All (40)
              </button>
            </div>
          </div>
          <p class="text-slate-400 text-xs mt-0.5">
            Clicking on canvas places active corner & auto-advances to next corner. Adjust with arrow keys or numeric inputs.
          </p>
        </div>

        <div class="flex items-center gap-2">
          <!-- Prev / Next Corner Navigation Buttons -->
          <div class="flex items-center bg-slate-950 rounded-lg p-0.5 border border-slate-800">
            <button
              class="p-1.5 rounded-md text-slate-300 hover:bg-slate-800 hover:text-cyan-400 transition cursor-pointer"
              @click="selectPrevCorner"
              title="Previous Corner"
            >
              <ChevronLeft :size="16" />
            </button>
            <span class="px-2 text-xs font-mono text-slate-400 select-none">{{ activeIndex }} / {{ totalCorners }}</span>
            <button
              class="p-1.5 rounded-md text-slate-300 hover:bg-slate-800 hover:text-cyan-400 transition cursor-pointer"
              @click="selectNextCorner"
              title="Next Corner"
            >
              <ChevronRight :size="16" />
            </button>
          </div>

          <div v-if="message" class="px-3 py-1.5 rounded-lg bg-emerald-500/15 text-emerald-400 text-xs font-medium border border-emerald-500/30">
            {{ message }}
          </div>

          <button
            class="inline-flex items-center gap-2 px-4 py-2 rounded-lg font-bold text-xs bg-gradient-to-r from-cyan-400 to-blue-500 text-slate-950 hover:opacity-90 transition cursor-pointer disabled:opacity-50"
            :disabled="saving"
            @click="handleSave"
          >
            <Save :size="16" />
            {{ saving ? 'Saving...' : 'Save Calibration' }}
          </button>
        </div>
      </div>

      <!-- 4-Column Grid of Corner Items -->
      <div class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-3">
        <div
          v-for="(c, idx) in visibleCorners"
          :key="c.name"
          class="p-2.5 rounded-xl border flex items-center justify-between gap-1.5 text-xs cursor-pointer transition select-none"
          :class="[
            c.name === activeCorner
              ? 'bg-cyan-500/15 border-cyan-400 text-cyan-300 font-bold ring-1 ring-cyan-400/40 shadow-lg shadow-cyan-500/10'
              : placedCorners.has(c.name)
              ? 'bg-emerald-950/20 border-emerald-500/40 text-emerald-300 hover:bg-emerald-900/30'
              : 'bg-slate-950 border-slate-800 text-slate-400 hover:bg-slate-800/40'
          ]"
          @click="activeCorner = c.name"
        >
          <div class="flex items-center gap-1.5 truncate">
            <span
              class="w-4 h-4 rounded-full flex items-center justify-center text-[10px] font-mono shrink-0"
              :class="[
                c.name === activeCorner
                  ? 'bg-cyan-400 text-slate-950 font-bold'
                  : placedCorners.has(c.name)
                  ? 'bg-emerald-500/20 text-emerald-400'
                  : 'bg-slate-800 text-slate-500'
              ]"
            >
              {{ idx + 1 }}
            </span>
            <span class="truncate">{{ c.name }}</span>
            <CheckCircle2 v-if="placedCorners.has(c.name) && c.name !== activeCorner" :size="13" class="text-emerald-400 shrink-0" />
          </div>

          <div class="flex items-center gap-1 shrink-0" @click.stop>
            <span class="text-[10px] text-slate-500 font-mono">X</span>
            <input
              type="number"
              :value="c.image_coord?.x ?? 0"
              @input="updateCornerCoord(c.name, 'x', ($event.target as HTMLInputElement).value)"
              @focus="activeCorner = c.name"
              class="w-14 px-1.5 py-0.5 rounded bg-slate-900 border border-slate-700 text-cyan-400 font-mono text-xs focus:outline-none focus:border-cyan-400 text-right"
              min="0"
              :max="canvasWidth"
            />
            <span class="text-[10px] text-slate-500 font-mono">Y</span>
            <input
              type="number"
              :value="c.image_coord?.y ?? 0"
              @input="updateCornerCoord(c.name, 'y', ($event.target as HTMLInputElement).value)"
              @focus="activeCorner = c.name"
              class="w-14 px-1.5 py-0.5 rounded bg-slate-900 border border-slate-700 text-cyan-400 font-mono text-xs focus:outline-none focus:border-cyan-400 text-right"
              min="0"
              :max="canvasHeight"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- Keyboard & Mouse Shortcuts Modal -->
    <div
      v-if="showShortcutsModal"
      class="fixed inset-0 z-50 flex items-center justify-center p-4 bg-slate-950/80 backdrop-blur-md transition-opacity"
      @click.self="showShortcutsModal = false"
    >
      <div class="bg-slate-900 border border-slate-800 rounded-2xl max-w-lg w-full p-6 shadow-2xl relative flex flex-col gap-4">
        <div class="flex items-center justify-between pb-3 border-b border-slate-800">
          <h3 class="text-base font-bold text-slate-100 flex items-center gap-2">
            <Keyboard class="text-cyan-400" :size="18" />
            Calibration Controls & Shortcuts
          </h3>
          <button
            class="p-1 rounded-lg text-slate-400 hover:text-slate-100 hover:bg-slate-800 transition cursor-pointer"
            @click="showShortcutsModal = false"
          >
            <X :size="18" />
          </button>
        </div>

        <div class="space-y-4 text-xs text-slate-300">
          <div>
            <h4 class="font-bold text-cyan-400 mb-2 uppercase text-[10px] tracking-wider">Point Placement & Auto-Advance</h4>
            <div class="grid grid-cols-2 gap-2">
              <div class="flex justify-between p-2 bg-slate-950 rounded-lg border border-slate-800">
                <span>Place Active Point</span>
                <kbd class="px-1.5 py-0.5 bg-slate-800 border border-slate-700 rounded text-cyan-300 font-mono text-[10px]">Left Click</kbd>
              </div>
              <div class="flex justify-between p-2 bg-slate-950 rounded-lg border border-slate-800">
                <span>Drag Existing Marker</span>
                <kbd class="px-1.5 py-0.5 bg-slate-800 border border-slate-700 rounded text-cyan-300 font-mono text-[10px]">Click & Drag</kbd>
              </div>
            </div>
          </div>

          <div>
            <h4 class="font-bold text-cyan-400 mb-2 uppercase text-[10px] tracking-wider">Pixel Precision Nudging</h4>
            <div class="grid grid-cols-2 gap-2">
              <div class="flex justify-between p-2 bg-slate-950 rounded-lg border border-slate-800">
                <span>1px Fine Nudge</span>
                <kbd class="px-1.5 py-0.5 bg-slate-800 border border-slate-700 rounded text-cyan-300 font-mono text-[10px]">Arrow Keys</kbd>
              </div>
              <div class="flex justify-between p-2 bg-slate-950 rounded-lg border border-slate-800">
                <span>10px Coarse Nudge</span>
                <kbd class="px-1.5 py-0.5 bg-slate-800 border border-slate-700 rounded text-cyan-300 font-mono text-[10px]">Shift + Arrows</kbd>
              </div>
            </div>
          </div>

          <div>
            <h4 class="font-bold text-cyan-400 mb-2 uppercase text-[10px] tracking-wider">Canvas Navigation</h4>
            <div class="grid grid-cols-2 gap-2">
              <div class="flex justify-between p-2 bg-slate-950 rounded-lg border border-slate-800">
                <span>Zoom In / Out</span>
                <kbd class="px-1.5 py-0.5 bg-slate-800 border border-slate-700 rounded text-cyan-300 font-mono text-[10px]">Mouse Wheel</kbd>
              </div>
              <div class="flex justify-between p-2 bg-slate-950 rounded-lg border border-slate-800">
                <span>Pan Canvas</span>
                <kbd class="px-1.5 py-0.5 bg-slate-800 border border-slate-700 rounded text-cyan-300 font-mono text-[10px]">Space+Drag / Middle Click</kbd>
              </div>
            </div>
          </div>

          <div>
            <h4 class="font-bold text-cyan-400 mb-2 uppercase text-[10px] tracking-wider">Magnifier Loupe</h4>
            <div class="p-2 bg-slate-950 rounded-lg border border-slate-800 flex justify-between">
              <span>Magnifier Loupe Boost</span>
              <kbd class="px-1.5 py-0.5 bg-slate-800 border border-slate-700 rounded text-cyan-300 font-mono text-[10px]">Toolbar 2x / 3x / 4x</kbd>
            </div>
          </div>
        </div>

        <div class="pt-3 border-t border-slate-800 flex justify-end">
          <button
            class="px-4 py-1.5 rounded-lg text-xs font-bold bg-cyan-500/20 text-cyan-300 border border-cyan-500/40 hover:bg-cyan-500/30 transition cursor-pointer"
            @click="showShortcutsModal = false"
          >
            Got it
          </button>
        </div>
      </div>
    </div>
  </div>
</template>


