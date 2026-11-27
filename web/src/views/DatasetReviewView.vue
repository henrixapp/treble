<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue';
import {
  Check,
  RefreshCw,
  Trash2,
  Save,
  AlertTriangle,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  Eye,
} from 'lucide-vue-next';
import { trebleClient } from '../client';
import DartboardCanvas from '../components/DartboardCanvas.vue';
import {
  CameraAnalysisData,
  DatasetCameraFrame,
  DatasetFilter,
  DatasetLabel,
  DatasetSampleSummary,
  Field,
  GetDatasetSampleResponse,
  Multiplicity,
  SingleDartScore,
  StatusType,
} from '../proto/service';

const filterMode = ref<DatasetFilter>(DatasetFilter.UNVERIFIED_MISMATCHES);
const samples = ref<DatasetSampleSummary[]>([]);
const totalSamples = ref(0);
const totalMismatches = ref(0);
const unverifiedMismatches = ref(0);

const selectedEventId = ref<string | null>(null);
const selectedSample = ref<GetDatasetSampleResponse | null>(null);

const loadingList = ref(false);
const loadingSample = ref(false);
const saving = ref(false);
const errorMsg = ref<string | null>(null);
const statusToast = ref<string | null>(null);

// Camera display options
const frameMode = ref<'current' | 'before'>('current');
const showOverlay = ref(true);

// Editable correction form state
const editFalsePositive = ref(false);
const editMultiplicity = ref<Multiplicity>(Multiplicity.SINGLE);
const editSection = ref<Field>(Field.TWENTY);
const editNotes = ref('');

const SECTORS: Array<{ label: string; value: Field }> = [
  ...Array.from({ length: 20 }, (_, i) => ({
    label: String(i + 1),
    value: (i + 1) as Field,
  })),
  { label: 'Bull (25)', value: Field.SINGLEBULL },
  { label: 'Miss (0)', value: Field.MISSFIELD },
];

const MULTIPLICITIES: Array<{ label: string; value: Multiplicity }> = [
  { label: 'Single', value: Multiplicity.SINGLE },
  { label: 'Double', value: Multiplicity.DOUBLE },
  { label: 'Treble', value: Multiplicity.TREBLE },
  { label: 'Miss', value: Multiplicity.MISS },
];

function formatLabel(label?: DatasetLabel): string {
  if (!label) return '—';
  if (label.status === 'FALSE_POSITIVE') return 'FALSE POSITIVE';
  if (label.status === 'MISS' || label.section === Field.MISSFIELD) return 'MISS';
  const multPrefix =
    label.multiplicity === Multiplicity.DOUBLE
      ? 'D'
      : label.multiplicity === Multiplicity.TREBLE
        ? 'T'
        : 'S';
  const secStr = label.section === Field.SINGLEBULL ? '25' : String(label.section);
  return `${multPrefix}${secStr}`;
}

function bytesToDataUrl(data: Uint8Array, encoding: string): string {
  if (!data || data.length === 0) return '';
  let binary = '';
  const chunkSize = 0x8000;
  for (let i = 0; i < data.length; i += chunkSize) {
    binary += String.fromCharCode(...data.subarray(i, i + chunkSize));
  }
  const mime = encoding === 'jpg' || encoding === 'jpeg' ? 'image/jpeg' : 'image/png';
  return `data:${mime};base64,${btoa(binary)}`;
}

const cameraAnalysisMap = computed<Record<string, CameraAnalysisData>>(() => {
  const map: Record<string, CameraAnalysisData> = {};
  for (const ca of selectedSample.value?.recorded_event?.camera_analyses ?? []) {
    map[ca.cam_id] = ca;
  }
  return map;
});

const cameraCards = computed(() => {
  const frames: DatasetCameraFrame[] = selectedSample.value?.camera_frames ?? [];
  return frames.map((f) => {
    const pic = frameMode.value === 'current' ? f.current_image : f.before_image;
    const analysis = cameraAnalysisMap.value[f.cam_id];
    return {
      cam_id: f.cam_id,
      url: pic ? bytesToDataUrl(pic.data, pic.encoding) : '',
      analysis,
    };
  });
});

const boardPreviewScores = computed<SingleDartScore[]>(() => {
  const list: SingleDartScore[] = [];
  const stored = selectedSample.value?.summary?.stored_label;
  const rerun = selectedSample.value?.summary?.rerun_prediction;
  if (stored?.coords) {
    list.push({
      multiplicity: stored.multiplicity,
      section: stored.section,
      coords: stored.coords,
      hit_zoom_jpeg: new Uint8Array(0),
      event_id: 'stored',
    });
  }
  if (rerun?.coords) {
    list.push({
      multiplicity: rerun.multiplicity,
      section: rerun.section,
      coords: rerun.coords,
      hit_zoom_jpeg: new Uint8Array(0),
      event_id: 'rerun',
    });
  }
  return list;
});

const selectedIndex = computed(() =>
  samples.value.findIndex((s) => s.event_id === selectedEventId.value)
);

function populateEditForm(summary?: DatasetSampleSummary) {
  const stored = summary?.stored_label;
  if (!stored) return;
  editFalsePositive.value = stored.status === 'FALSE_POSITIVE';
  editMultiplicity.value = stored.multiplicity ?? Multiplicity.SINGLE;
  editSection.value = stored.section ?? Field.TWENTY;
  editNotes.value = stored.notes ?? '';
}

async function fetchSamples(rerunPipeline: boolean = false) {
  loadingList.value = true;
  errorMsg.value = null;
  try {
    const res = await trebleClient.listDatasetSamples(filterMode.value, rerunPipeline);
    samples.value = res.samples;
    totalSamples.value = res.total_samples;
    totalMismatches.value = res.total_mismatches;
    unverifiedMismatches.value = res.unverified_mismatches;

    if (res.samples.length === 0) {
      selectedEventId.value = null;
      selectedSample.value = null;
    } else if (!res.samples.some((s) => s.event_id === selectedEventId.value)) {
      await selectSample(res.samples[0].event_id);
    }
  } catch (err: any) {
    errorMsg.value = `Failed to load dataset samples: ${err?.message || err}`;
  } finally {
    loadingList.value = false;
  }
}

async function selectSample(eventId: string, rerunPipeline: boolean = false) {
  selectedEventId.value = eventId;
  loadingSample.value = true;
  errorMsg.value = null;
  try {
    const res = await trebleClient.getDatasetSample(eventId, rerunPipeline);
    selectedSample.value = res;
    populateEditForm(res.summary);
    if (rerunPipeline && res.summary) {
      const idx = samples.value.findIndex((s) => s.event_id === eventId);
      if (idx !== -1) {
        samples.value[idx] = res.summary;
      }
      await fetchSamples(false);
    }
  } catch (err: any) {
    errorMsg.value = `Failed to load sample ${eventId}: ${err?.message || err}`;
  } finally {
    loadingSample.value = false;
  }
}

function showToast(msg: string) {
  statusToast.value = msg;
  setTimeout(() => {
    if (statusToast.value === msg) statusToast.value = null;
  }, 2500);
}

async function markCorrect() {
  const summary = selectedSample.value?.summary;
  if (!summary || saving.value) return;
  saving.value = true;
  errorMsg.value = null;
  try {
    const stored = summary.stored_label;
    const res = await trebleClient.verifyDatasetSample(summary.event_id, {
      updatedLabel: {
        status: stored?.status || 'HIT',
        multiplicity: stored?.multiplicity ?? Multiplicity.MISS,
        section: stored?.section ?? Field.MISSFIELD,
        coords: stored?.coords,
        verified: true,
        notes: editNotes.value,
        feedback_source: 'review',
      },
    });
    if (res.status !== StatusType.SUCCESS) {
      errorMsg.value = res.status_text;
    } else {
      showToast(`Confirmed ${summary.event_id}`);
      await fetchSamples(false);
    }
  } catch (err: any) {
    errorMsg.value = `Verify failed: ${err?.message || err}`;
  } finally {
    saving.value = false;
  }
}

async function saveCorrection() {
  const summary = selectedSample.value?.summary;
  if (!summary || saving.value) return;
  saving.value = true;
  errorMsg.value = null;
  try {
    const isFp = editFalsePositive.value;
    const isMiss =
      !isFp &&
      (editSection.value === Field.MISSFIELD ||
        editMultiplicity.value === Multiplicity.MISS);
    const status = isFp ? 'FALSE_POSITIVE' : isMiss ? 'MISS' : 'HIT';
    const res = await trebleClient.verifyDatasetSample(summary.event_id, {
      updatedLabel: {
        status,
        multiplicity: isFp || isMiss ? Multiplicity.MISS : editMultiplicity.value,
        section: isFp || isMiss ? Field.MISSFIELD : editSection.value,
        coords: summary.stored_label?.coords,
        verified: true,
        notes: editNotes.value,
        feedback_source: 'review',
      },
    });
    if (res.status !== StatusType.SUCCESS) {
      errorMsg.value = res.status_text;
    } else {
      showToast(`Saved correction for ${summary.event_id}`);
      await fetchSamples(false);
    }
  } catch (err: any) {
    errorMsg.value = `Save failed: ${err?.message || err}`;
  } finally {
    saving.value = false;
  }
}

async function deleteSample() {
  const summary = selectedSample.value?.summary;
  if (!summary || saving.value) return;
  if (!window.confirm(`Permanently delete dataset sample "${summary.event_id}"?`)) {
    return;
  }
  saving.value = true;
  errorMsg.value = null;
  try {
    const res = await trebleClient.verifyDatasetSample(summary.event_id, {
      deleteSample: true,
    });
    if (res.status !== StatusType.SUCCESS) {
      errorMsg.value = res.status_text;
    } else {
      showToast(`Deleted ${summary.event_id}`);
      await fetchSamples(false);
    }
  } catch (err: any) {
    errorMsg.value = `Delete failed: ${err?.message || err}`;
  } finally {
    saving.value = false;
  }
}

function stepSample(delta: number) {
  if (samples.value.length === 0) return;
  const nextIdx = Math.max(
    0,
    Math.min(samples.value.length - 1, selectedIndex.value + delta)
  );
  if (nextIdx !== selectedIndex.value) {
    selectSample(samples.value[nextIdx].event_id);
  }
}

function handleKeydown(e: KeyboardEvent) {
  const tag = (e.target as HTMLElement)?.tagName;
  if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT') return;
  if (e.key === 'ArrowLeft') stepSample(-1);
  else if (e.key === 'ArrowRight') stepSample(1);
  else if (e.key === 'c' || e.key === 'C') markCorrect();
  else if (e.key === 's' || e.key === 'S') saveCorrection();
  else if (e.key === 'd' || e.key === 'D') deleteSample();
}

watch(filterMode, () => {
  fetchSamples(false);
});

onMounted(() => {
  fetchSamples(false);
  window.addEventListener('keydown', handleKeydown);
});

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeydown);
});
</script>

<template>
  <div class="space-y-4">
    <!-- Top Control Bar -->
    <div class="flex flex-wrap items-center justify-between gap-4 bg-slate-900/70 border border-slate-800 rounded-xl p-4">
      <div class="flex items-center gap-3 flex-wrap">
        <h2 class="text-lg font-bold text-slate-100">Dataset Store Review</h2>
        <span class="px-2.5 py-1 text-xs font-mono rounded-full bg-amber-500/15 text-amber-300 border border-amber-400/30">
          {{ unverifiedMismatches }} unverified mismatches
        </span>
        <span class="px-2.5 py-1 text-xs font-mono rounded-full bg-slate-800 text-slate-300 border border-slate-700">
          {{ totalMismatches }} / {{ totalSamples }} mismatches total
        </span>
      </div>

      <div class="flex items-center gap-3 flex-wrap">
        <div class="flex bg-slate-950 p-1 rounded-lg border border-slate-800 text-xs font-semibold">
          <button
            class="px-3 py-1.5 rounded-md transition cursor-pointer"
            :class="filterMode === DatasetFilter.UNVERIFIED_MISMATCHES ? 'bg-cyan-500/20 text-cyan-300' : 'text-slate-400 hover:text-slate-200'"
            @click="filterMode = DatasetFilter.UNVERIFIED_MISMATCHES"
          >
            Unverified Mismatches
          </button>
          <button
            class="px-3 py-1.5 rounded-md transition cursor-pointer"
            :class="filterMode === DatasetFilter.ALL_MISMATCHES ? 'bg-cyan-500/20 text-cyan-300' : 'text-slate-400 hover:text-slate-200'"
            @click="filterMode = DatasetFilter.ALL_MISMATCHES"
          >
            All Mismatches
          </button>
          <button
            class="px-3 py-1.5 rounded-md transition cursor-pointer"
            :class="filterMode === DatasetFilter.ALL_SAMPLES ? 'bg-cyan-500/20 text-cyan-300' : 'text-slate-400 hover:text-slate-200'"
            @click="filterMode = DatasetFilter.ALL_SAMPLES"
          >
            All Samples
          </button>
        </div>

        <button
          class="flex items-center gap-2 px-3.5 py-2 text-xs font-semibold rounded-lg bg-cyan-500/15 text-cyan-300 border border-cyan-400/30 hover:bg-cyan-500/25 transition cursor-pointer disabled:opacity-50"
          :disabled="loadingList"
          @click="fetchSamples(true)"
        >
          <RefreshCw :size="14" :class="{ 'animate-spin': loadingList }" />
          Re-run Pipeline
        </button>
      </div>
    </div>

    <!-- Error / Toast -->
    <div v-if="errorMsg" class="p-3 rounded-lg bg-rose-500/15 border border-rose-500/40 text-rose-300 text-sm">
      {{ errorMsg }}
    </div>
    <div v-if="statusToast" class="p-3 rounded-lg bg-emerald-500/15 border border-emerald-500/40 text-emerald-300 text-sm">
      {{ statusToast }}
    </div>

    <!-- Main Split Layout -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-4">
      <!-- Queue Sidebar -->
      <aside class="lg:col-span-3 bg-slate-900/60 border border-slate-800 rounded-xl p-3 max-h-[75vh] overflow-y-auto space-y-2">
        <div v-if="loadingList && samples.length === 0" class="text-sm text-slate-400 p-4 text-center">
          Evaluating dataset samples...
        </div>
        <div v-else-if="samples.length === 0" class="text-sm text-slate-400 p-4 text-center">
          No samples match the selected filter.
        </div>

        <button
          v-for="item in samples"
          :key="item.event_id"
          class="w-full text-left p-2.5 rounded-lg border transition cursor-pointer"
          :class="
            item.event_id === selectedEventId
              ? 'bg-cyan-500/15 border-cyan-400/50'
              : 'bg-slate-950/60 border-slate-800 hover:border-slate-700'
          "
          @click="selectSample(item.event_id)"
        >
          <div class="flex items-center justify-between gap-2">
            <span class="text-xs font-mono text-slate-200 truncate">{{ item.event_id }}</span>
            <CheckCircle2 v-if="item.stored_label?.verified" :size="14" class="text-emerald-400 shrink-0" />
            <AlertTriangle v-else-if="item.is_mismatch" :size="14" class="text-amber-400 shrink-0" />
          </div>
          <div class="mt-1.5 flex items-center justify-between text-[11px] font-mono">
            <span class="text-emerald-300">Stored: {{ formatLabel(item.stored_label) }}</span>
            <span :class="item.is_mismatch ? 'text-rose-300' : 'text-slate-400'">
              Rerun: {{ item.has_rerun ? formatLabel(item.rerun_prediction) : '—' }}
            </span>
          </div>
        </button>
      </aside>

      <!-- Inspection & Correction Workspace -->
      <section class="lg:col-span-9 space-y-4">
        <div v-if="!selectedSample && !loadingSample" class="bg-slate-900/60 border border-slate-800 rounded-xl p-12 text-center text-slate-400">
          Select a sample from the queue to inspect frames and verify labels.
        </div>

        <template v-else-if="selectedSample">
          <!-- Comparison Banner -->
          <div class="bg-slate-900/70 border border-slate-800 rounded-xl p-4 flex flex-wrap items-center justify-between gap-4">
            <div class="flex items-center gap-4 flex-wrap">
              <div class="flex items-center gap-1">
                <button
                  class="p-1.5 rounded-lg border border-slate-700 text-slate-300 hover:bg-slate-800 disabled:opacity-30 cursor-pointer"
                  :disabled="selectedIndex <= 0"
                  @click="stepSample(-1)"
                >
                  <ChevronLeft :size="16" />
                </button>
                <button
                  class="p-1.5 rounded-lg border border-slate-700 text-slate-300 hover:bg-slate-800 disabled:opacity-30 cursor-pointer"
                  :disabled="selectedIndex >= samples.length - 1"
                  @click="stepSample(1)"
                >
                  <ChevronRight :size="16" />
                </button>
              </div>
              <div>
                <div class="text-xs font-mono text-slate-400">{{ selectedSample.summary?.event_id }}</div>
                <div class="flex items-center gap-3 mt-1">
                  <span class="px-2.5 py-0.5 rounded bg-emerald-500/15 border border-emerald-500/30 text-emerald-300 text-xs font-mono font-bold">
                    Stored: {{ formatLabel(selectedSample.summary?.stored_label) }}
                  </span>
                  <span class="px-2.5 py-0.5 rounded bg-rose-500/15 border border-rose-500/30 text-rose-300 text-xs font-mono font-bold">
                    Rerun: {{ selectedSample.summary?.has_rerun ? formatLabel(selectedSample.summary?.rerun_prediction) : 'Not run' }}
                  </span>
                  <span class="text-xs text-slate-400 font-mono">
                    stage={{ selectedSample.summary?.rerun_stage_name }}
                  </span>
                </div>
              </div>
            </div>

            <div class="flex items-center gap-2 text-xs">
              <button
                class="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-cyan-500/15 border border-cyan-400/30 text-cyan-300 hover:bg-cyan-500/25 transition cursor-pointer disabled:opacity-50"
                :disabled="loadingSample"
                @click="selectedSample.summary?.event_id && selectSample(selectedSample.summary.event_id, true)"
              >
                <RefreshCw :size="14" :class="{ 'animate-spin': loadingSample }" />
                Re-run Sample
              </button>
              <button
                class="px-3 py-1.5 rounded-lg border transition cursor-pointer"
                :class="frameMode === 'current' ? 'bg-cyan-500/20 border-cyan-400/40 text-cyan-300' : 'border-slate-700 text-slate-400'"
                @click="frameMode = frameMode === 'current' ? 'before' : 'current'"
              >
                Frame: {{ frameMode }}
              </button>
              <button
                class="flex items-center gap-1.5 px-3 py-1.5 rounded-lg border transition cursor-pointer"
                :class="showOverlay ? 'bg-cyan-500/20 border-cyan-400/40 text-cyan-300' : 'border-slate-700 text-slate-400'"
                @click="showOverlay = !showOverlay"
              >
                <Eye :size="14" />
                Overlay
              </button>
            </div>
          </div>

          <!-- Camera Frames + 2D Board -->
          <div class="grid grid-cols-1 xl:grid-cols-12 gap-4">
            <div class="xl:col-span-8 grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div
                v-for="cam in cameraCards"
                :key="cam.cam_id"
                class="bg-slate-900/70 border border-slate-800 rounded-xl overflow-hidden"
              >
                <div class="px-3 py-1.5 border-b border-slate-800 flex items-center justify-between text-xs font-mono text-slate-300">
                  <span>Cam {{ cam.cam_id }}</span>
                  <span v-if="cam.analysis?.motion_detected" class="text-emerald-400">
                    motion ({{ cam.analysis.changed_pixels }}px)
                  </span>
                </div>
                <div class="relative bg-black aspect-video">
                  <img
                    v-if="cam.url"
                    :src="cam.url"
                    :alt="`Camera ${cam.cam_id}`"
                    class="w-full h-full object-contain"
                  />
                  <svg
                    v-if="showOverlay && cam.analysis"
                    viewBox="0 0 1280 720"
                    class="absolute inset-0 w-full h-full pointer-events-none"
                  >
                    <line
                      v-for="(wire, idx) in cam.analysis.projected_wires"
                      :key="`w-${idx}`"
                      :x1="wire.a?.x ?? 0"
                      :y1="wire.a?.y ?? 0"
                      :x2="wire.b?.x ?? 0"
                      :y2="wire.b?.y ?? 0"
                      stroke="rgba(34,211,238,0.35)"
                      stroke-width="1.5"
                    />
                    <line
                      v-if="cam.analysis.detected_dart_line"
                      :x1="cam.analysis.detected_dart_line.a?.x ?? 0"
                      :y1="cam.analysis.detected_dart_line.a?.y ?? 0"
                      :x2="cam.analysis.detected_dart_line.b?.x ?? 0"
                      :y2="cam.analysis.detected_dart_line.b?.y ?? 0"
                      stroke="#10b981"
                      stroke-width="3"
                    />
                  </svg>
                </div>
              </div>
            </div>

            <!-- 2D Dartboard & Correction Controls -->
            <div class="xl:col-span-4 space-y-4">
              <div class="bg-slate-900/70 border border-slate-800 rounded-xl p-3 flex flex-col items-center">
                <DartboardCanvas :scores="boardPreviewScores" :width="260" :height="260" />
              </div>

              <div class="bg-slate-900/70 border border-slate-800 rounded-xl p-4 space-y-3">
                <div class="flex items-center justify-between">
                  <span class="text-sm font-bold text-slate-200">Verification & Correction</span>
                  <label class="flex items-center gap-2 text-xs text-rose-300 cursor-pointer">
                    <input v-model="editFalsePositive" type="checkbox" class="rounded" />
                    False Positive
                  </label>
                </div>

                <div v-if="!editFalsePositive" class="space-y-2">
                  <div class="grid grid-cols-4 gap-1.5">
                    <button
                      v-for="m in MULTIPLICITIES"
                      :key="m.value"
                      class="py-1.5 text-xs font-semibold rounded border transition cursor-pointer"
                      :class="editMultiplicity === m.value ? 'bg-cyan-500/20 border-cyan-400 text-cyan-300' : 'border-slate-700 text-slate-400 hover:text-slate-200'"
                      @click="editMultiplicity = m.value"
                    >
                      {{ m.label }}
                    </button>
                  </div>

                  <div class="grid grid-cols-5 gap-1">
                    <button
                      v-for="s in SECTORS"
                      :key="s.value"
                      class="py-1 text-xs font-mono rounded border transition cursor-pointer"
                      :class="editSection === s.value ? 'bg-emerald-500/20 border-emerald-400 text-emerald-300' : 'border-slate-800 text-slate-300 hover:border-slate-600'"
                      @click="editSection = s.value"
                    >
                      {{ s.label }}
                    </button>
                  </div>
                </div>

                <input
                  v-model="editNotes"
                  type="text"
                  placeholder="Optional review notes..."
                  class="w-full px-3 py-1.5 text-xs rounded-lg bg-slate-950 border border-slate-800 text-slate-200 focus:outline-none focus:border-cyan-500"
                />

                <div class="flex flex-wrap gap-2 pt-1">
                  <button
                    class="flex-1 flex items-center justify-center gap-1.5 px-3 py-2 text-xs font-bold rounded-lg bg-emerald-500/20 border border-emerald-400/40 text-emerald-300 hover:bg-emerald-500/30 transition cursor-pointer disabled:opacity-50"
                    :disabled="saving"
                    title="Shortcut: C"
                    @click="markCorrect"
                  >
                    <Check :size="14" />
                    Mark Correct (C)
                  </button>
                  <button
                    class="flex-1 flex items-center justify-center gap-1.5 px-3 py-2 text-xs font-bold rounded-lg bg-cyan-500/20 border border-cyan-400/40 text-cyan-300 hover:bg-cyan-500/30 transition cursor-pointer disabled:opacity-50"
                    :disabled="saving"
                    title="Shortcut: S"
                    @click="saveCorrection"
                  >
                    <Save :size="14" />
                    Save Edit (S)
                  </button>
                  <button
                    class="flex items-center justify-center gap-1 px-3 py-2 text-xs font-bold rounded-lg bg-rose-500/15 border border-rose-500/40 text-rose-300 hover:bg-rose-500/25 transition cursor-pointer disabled:opacity-50"
                    :disabled="saving"
                    title="Shortcut: D"
                    @click="deleteSample"
                  >
                    <Trash2 :size="14" />
                  </button>
                </div>
              </div>
            </div>
          </div>
        </template>
      </section>
    </div>
  </div>
</template>
