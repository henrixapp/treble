<script setup lang="ts">
import { ref, computed, toRef, watch, onMounted, onUnmounted, defineComponent, h } from 'vue';
import { CvDebugEvent, CameraDebugData, DebugImageInfo, Line } from '../proto/service';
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
} from 'lucide-vue-next';

// Internal component for displaying a camera debug frame with SVG overlay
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
    showLineOverlay: { type: Boolean, default: true },
    showWireOverlay: { type: Boolean, default: true },
    isGrid: { type: Boolean, default: false },
    lineDisagreement: { type: Boolean, default: false },
    inlierRatio: { type: Number, default: 0 },
  },
  emits: ['select'],
  setup(props, { emit }) {
    const imageIdRef = toRef(props, 'imageId');
    const { imageUrl, loading, error } = useDebugImage(imageIdRef);

    const viewBox = computed(() => `0 0 ${props.width || 640} ${props.height || 480}`);

    return () => {
      const renderOverlaySVG = () => {
        if (!props.showLineOverlay && !props.showWireOverlay) return null;

        const elements: any[] = [];

        // Render projected dartboard wires (20 radial lines)
        if (props.showWireOverlay && props.projectedWires && props.projectedWires.length > 0) {
          props.projectedWires.forEach((wire, idx) => {
            if (wire.a && wire.b) {
              elements.push(
                h('line', {
                  key: `wire-${idx}`,
                  x1: wire.a.x,
                  y1: wire.a.y,
                  x2: wire.b.x,
                  y2: wire.b.y,
                  stroke: 'rgba(168, 85, 247, 0.7)',
                  'stroke-width': 1.8,
                  'stroke-dasharray': '4,3',
                  class: 'drop-shadow-[0_0_4px_rgba(168,85,247,0.5)]',
                })
              );
            }
          });
        }

        // Render main PCA dart line
        if (props.showLineOverlay && props.dartLine && props.dartLine.a && props.dartLine.b) {
          const { a, b } = props.dartLine;
          elements.push(
            h('line', {
              key: 'pca-line',
              x1: a.x,
              y1: a.y,
              x2: b.x,
              y2: b.y,
              stroke: '#f43f5e',
              'stroke-width': 3.5,
              'stroke-linecap': 'round',
              class: 'drop-shadow-[0_0_8px_rgba(244,63,94,0.8)]',
            }),
            h('circle', { key: 'pca-a', cx: a.x, cy: a.y, r: 6, fill: '#f43f5e', stroke: '#ffffff', 'stroke-width': 2 }),
            h('circle', { key: 'pca-b', cx: b.x, cy: b.y, r: 6, fill: '#3b82f6', stroke: '#ffffff', 'stroke-width': 2 }),
            h(
              'text',
              {
                key: 'txt-a',
                x: a.x + 8,
                y: a.y - 8,
                fill: '#f43f5e',
                'font-size': 14,
                'font-family': 'monospace',
                'font-weight': 'bold',
              },
              `P1 (${a.x.toFixed(0)}, ${a.y.toFixed(0)})`
            ),
            h(
              'text',
              {
                key: 'txt-b',
                x: b.x + 8,
                y: b.y + 16,
                fill: '#60a5fa',
                'font-size': 14,
                'font-family': 'monospace',
                'font-weight': 'bold',
              },
              `P2 (${b.x.toFixed(0)}, ${b.y.toFixed(0)})`
            )
          );
        }

        if (elements.length === 0) return null;

        return h(
          'svg',
          {
            viewBox: viewBox.value,
            class: 'absolute inset-0 w-full h-full pointer-events-none z-10',
            preserveAspectRatio: 'xMidYMid meet',
          },
          elements
        );
      };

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
            // Card Image Body with SVG overlay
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
                  : imageUrl.value
                  ? h('div', { class: 'relative w-full h-full flex items-center justify-center' }, [
                      h('img', {
                        src: imageUrl.value,
                        alt: props.label,
                        class: 'max-w-full max-h-full object-contain rounded transition group-hover:scale-[1.01]',
                      }),
                      renderOverlaySVG(),
                    ])
                  : null,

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
                      [h(Maximize2, { size: 13 }), 'Click to Enlarge']
                    ),
                  ]
                ),
              ]
            ),
          ]
        );
      }

      // Single Expanded View Rendering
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
          : imageUrl.value
          ? h('div', { class: 'relative inline-block max-w-full max-h-[64vh] rounded-xl overflow-hidden border border-slate-800 shadow-2xl bg-black' }, [
              h('img', {
                src: imageUrl.value,
                alt: props.label,
                class: 'max-w-full max-h-[64vh] object-contain block rounded-xl',
              }),
              renderOverlaySVG(),
            ])
          : null,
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

// Overlay Toggles
const showLineOverlay = ref<boolean>(true);
const showWireOverlay = ref<boolean>(true);

// Extract camera debug data from event if present
const cameraDataList = computed<CameraDebugData[]>(() => {
  if (props.event && props.event.camera_debug_data && props.event.camera_debug_data.length > 0) {
    return props.event.camera_debug_data;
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

const isModalOpen = computed(() => normalizedImages.value.length > 0 || !!props.event);

watch(
  () => [props.event, props.images],
  () => {
    activeImageIndex.value = 0;
    if (normalizedImages.value.length > 1) {
      viewMode.value = 'grid';
    } else {
      viewMode.value = 'single';
    }
  },
  { immediate: true }
);

function handleKeyDown(e: KeyboardEvent) {
  if (e.key === 'Escape' && isModalOpen.value) {
    emit('close');
  } else if (e.key === 'ArrowRight' && viewMode.value === 'single' && filteredImages.value.length > 1) {
    activeImageIndex.value = (activeImageIndex.value + 1) % filteredImages.value.length;
  } else if (e.key === 'ArrowLeft' && viewMode.value === 'single' && filteredImages.value.length > 1) {
    activeImageIndex.value =
      (activeImageIndex.value - 1 + filteredImages.value.length) % filteredImages.value.length;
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
</script>

<template>
  <div
    v-if="isModalOpen"
    class="fixed inset-0 bg-black/85 backdrop-blur-md z-[1000] flex items-center justify-center p-4 md:p-6"
    @click="emit('close')"
  >
    <div
      class="bg-slate-900 border border-slate-800 rounded-2xl max-w-6xl w-full max-h-[94vh] flex flex-col shadow-2xl overflow-hidden"
      @click.stop
    >
      <!-- Modal Header -->
      <div class="flex flex-wrap items-center justify-between px-6 py-4 border-b border-slate-800 bg-slate-950/70 gap-3">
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

        <!-- Controls / View Toggles & Overlay Controls -->
        <div class="flex flex-wrap items-center gap-3">
          <!-- SVG Overlay Toggle Checkboxes -->
          <div class="flex items-center gap-3 bg-slate-950 px-3 py-1.5 rounded-xl border border-slate-800 text-xs font-mono">
            <span class="text-slate-400 font-semibold flex items-center gap-1">
              <Crosshair :size="13" class="text-cyan-400" /> Overlays:
            </span>
            <label class="flex items-center gap-1.5 cursor-pointer text-slate-300 hover:text-cyan-300">
              <input v-model="showLineOverlay" type="checkbox" class="accent-cyan-500 rounded cursor-pointer" />
              <span>PCA Line</span>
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

      <!-- Sub-Navigation Filters Bar -->
      <div v-if="normalizedImages.length > 1" class="px-6 py-2.5 border-b border-slate-800 bg-slate-950/50 flex flex-wrap items-center justify-between gap-3 text-xs">
        <!-- Camera Tabs -->
        <div class="flex items-center gap-1.5 overflow-x-auto py-0.5">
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

        <!-- Image Type Toggle (Raw / Delta / Thresh) -->
        <div v-if="typeOptions.length > 1" class="flex items-center gap-1.5">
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

      <!-- Modal Content Body -->
      <div class="p-6 flex-1 bg-black/95 overflow-y-auto min-h-[420px] max-h-[72vh]">
        <!-- Grid View -->
        <div v-if="viewMode === 'grid'" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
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
            :line-disagreement="cameraDisagreementMap[img.cam_id] || false"
            :inlier-ratio="cameraInlierRatioMap[img.cam_id] || 0"
            :show-line-overlay="showLineOverlay"
            :show-wire-overlay="showWireOverlay"
            :is-grid="true"
            @select="selectGridItem(img)"
          />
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
            :line-disagreement="cameraDisagreementMap[activeImage.cam_id] || false"
            :inlier-ratio="cameraInlierRatioMap[activeImage.cam_id] || 0"
            :show-line-overlay="showLineOverlay"
            :show-wire-overlay="showWireOverlay"
            :is-grid="false"
          />

          <button
            v-if="filteredImages.length > 1"
            class="absolute right-2 top-1/2 -translate-y-1/2 p-3 rounded-full bg-slate-900/90 border border-slate-700 text-slate-200 hover:bg-cyan-500/20 hover:text-cyan-400 transition cursor-pointer shadow-2xl z-20"
            title="Next Frame (Right Arrow)"
            @click="activeImageIndex = (activeImageIndex + 1) % filteredImages.length"
          >
            <ChevronRight :size="24" />
          </button>

          <!-- Single View Footer Info Bar -->
          <div class="mt-4 flex flex-wrap items-center justify-between w-full px-5 py-3 bg-slate-950/90 border border-slate-800 rounded-xl text-xs font-mono gap-3">
            <div class="flex flex-wrap items-center gap-3 text-slate-300">
              <span class="text-cyan-400 font-bold flex items-center gap-1">
                <Camera :size="14" /> Cam {{ activeImage.cam_id }}
              </span>
              <span class="text-slate-600">•</span>
              <span class="capitalize text-slate-300">Type: {{ activeImage.image_type || 'raw' }}</span>
              <span class="text-slate-600">•</span>
              <span class="text-slate-500">Res: {{ activeImage.width || 640 }}x{{ activeImage.height || 480 }}</span>
              <span class="text-slate-600">•</span>
              <span class="text-slate-500">ID: {{ activeImage.image_id }}</span>
            </div>

            <div v-if="filteredImages.length > 1" class="text-slate-400 font-semibold">
              {{ activeImageIndex + 1 }} / {{ filteredImages.length }}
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
