<script setup lang="ts">
import { computed } from 'vue';
import { SystemStatus, SystemStatus_State } from '../proto/service';
import { useStreamSystemStatus } from '../composables/useStreamSystemStatus';
import { Activity, Camera, AlertTriangle, CheckCircle, RefreshCw } from 'lucide-vue-next';

const props = defineProps<{
  status?: SystemStatus | null;
  connected?: boolean;
  systemFps?: number;
}>();

const hookResult = useStreamSystemStatus();

const effectiveStatus = computed(() => props.status !== undefined ? props.status : hookResult.status.value);
const effectiveConnected = computed(() => props.connected !== undefined ? props.connected : hookResult.connected.value);
const effectiveFps = computed(() => props.systemFps !== undefined ? props.systemFps : hookResult.systemFps.value);

const STATE_CONFIG: Record<
  SystemStatus_State,
  { label: string; bg: string; color: string; border: string; animate?: boolean }
> = {
  [SystemStatus_State.UNINITIALIZED]: {
    label: 'UNINITIALIZED',
    bg: 'rgba(107, 114, 128, 0.2)',
    color: '#9CA3AF',
    border: 'rgba(107, 114, 128, 0.4)',
  },
  [SystemStatus_State.IDLE]: {
    label: 'ENGINE IDLE',
    bg: 'rgba(16, 185, 129, 0.15)',
    color: '#10B981',
    border: 'rgba(16, 185, 129, 0.3)',
  },
  [SystemStatus_State.MOTION_DETECTED]: {
    label: 'MOTION DETECTED',
    bg: 'rgba(0, 242, 254, 0.2)',
    color: '#00F2FE',
    border: 'rgba(0, 242, 254, 0.5)',
    animate: true,
  },
  [SystemStatus_State.PROCESSING_DART]: {
    label: 'PROCESSING DART',
    bg: 'rgba(245, 158, 11, 0.2)',
    color: '#F59E0B',
    border: 'rgba(245, 158, 11, 0.5)',
    animate: true,
  },
  [SystemStatus_State.CALIBRATING]: {
    label: 'CALIBRATING',
    bg: 'rgba(168, 85, 247, 0.2)',
    color: '#C084FC',
    border: 'rgba(168, 85, 247, 0.5)',
    animate: true,
  },
  [SystemStatus_State.ERROR]: {
    label: 'ENGINE ERROR',
    bg: 'rgba(239, 68, 68, 0.2)',
    color: '#EF4444',
    border: 'rgba(239, 68, 68, 0.5)',
  },
  [SystemStatus_State.OVERMOTION_DETECTED]: {
    label: 'OVERMOTION DETECTED',
    bg: 'rgba(239, 68, 68, 0.2)',
    color: '#EF4444',
    border: 'rgba(239, 68, 68, 0.5)',
  },
  [SystemStatus_State.TRIANGULATION_FAILED]: {
    label: 'TRIANGULATION FAILED',
    bg: 'rgba(249, 115, 22, 0.2)',
    color: '#F97316',
    border: 'rgba(249, 115, 22, 0.5)',
  },
};

const stateEnum = computed(() => effectiveStatus.value?.state ?? SystemStatus_State.UNINITIALIZED);
const stateCfg = computed(() => STATE_CONFIG[stateEnum.value] || STATE_CONFIG[SystemStatus_State.UNINITIALIZED]);
</script>

<template>
  <div class="flex items-center gap-3 flex-wrap">
    <!-- State Badge -->
    <div
      class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold tracking-wider uppercase"
      :class="{ pulse: stateCfg.animate }"
      :style="{
        background: stateCfg.bg,
        color: stateCfg.color,
        border: `1px solid ${stateCfg.border}`,
      }"
    >
      <AlertTriangle v-if="stateEnum === SystemStatus_State.ERROR" :size="13" />
      <RefreshCw v-else-if="stateCfg.animate" :size="13" class="spin-icon" />
      <CheckCircle v-else :size="13" />
      {{ stateCfg.label }}
    </div>

    <!-- System FPS -->
    <div class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg bg-slate-800/60 border border-slate-700/60 text-xs font-mono text-slate-300">
      <Activity :size="13" class="text-cyan-400" />
      <span>{{ effectiveFps > 0 ? effectiveFps.toFixed(1) : '0.0' }} FPS</span>
    </div>

    <!-- Cameras Status Badges -->
    <div v-if="effectiveStatus?.camera_statuses && effectiveStatus.camera_statuses.length > 0" class="flex items-center gap-1.5">
      <div
        v-for="cam in effectiveStatus.camera_statuses"
        :key="cam.cam_id"
        class="inline-flex items-center gap-1 px-2 py-0.5 rounded text-[11px] font-mono"
        :class="
          !cam.connected
            ? 'bg-rose-500/10 border border-rose-500/30 text-rose-400'
            : cam.calibration_suspect
              ? 'bg-amber-500/15 border border-amber-500/50 text-amber-300'
              : 'bg-emerald-500/10 border border-emerald-500/30 text-emerald-400'
        "
        :title="
          !cam.connected
            ? `Cam ${cam.cam_id}: Disconnected`
            : cam.calibration_suspect
              ? `Cam ${cam.cam_id}: ${cam.calibration_warning || 'Calibration suspect'} (${cam.fps.toFixed(1)} FPS)`
              : `Cam ${cam.cam_id}: ${cam.fps.toFixed(1)} FPS, ${cam.dropped_frames} dropped`
        "
      >
        <AlertTriangle v-if="cam.connected && cam.calibration_suspect" :size="11" />
        <Camera v-else :size="11" />
        <span>C{{ cam.cam_id }}: {{ cam.connected ? (cam.calibration_suspect ? 'CAL!' : `${cam.fps.toFixed(0)}fps`) : 'OFF' }}</span>
      </div>
    </div>

    <!-- Stream Connection Indicator -->
    <div class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold border border-slate-700 bg-slate-900" :class="effectiveConnected ? 'text-emerald-400' : 'text-slate-500'">
      <span
        class="w-1.75 h-1.75 rounded-full"
        :class="effectiveConnected ? 'bg-emerald-400 shadow-[0_0_8px_#10B981]' : 'bg-rose-500'"
      />
      {{ effectiveConnected ? 'Live' : 'Connecting' }}
    </div>
  </div>
</template>
