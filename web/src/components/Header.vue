<script setup lang="ts">
import { Crosshair, Camera, Activity, Layers, Database } from 'lucide-vue-next';
import SystemStatusBadge from './SystemStatusBadge.vue';
import { SystemStatus } from '../proto/service';

export type TabType = 'scoreboard' | 'calibration' | 'cameras' | 'debug' | 'dataset';

defineProps<{
  activeTab: TabType;
  isOnline: boolean;
  systemStatus?: SystemStatus | null;
  systemFps?: number;
  debugEventCount?: number;
}>();

const emit = defineEmits<{
  (e: 'update:activeTab', tab: TabType): void;
}>();

function selectTab(tab: TabType) {
  emit('update:activeTab', tab);
}
</script>

<template>
  <header class="flex items-center justify-between px-8 py-4 bg-slate-900/85 backdrop-blur-md border-b border-slate-800 sticky top-0 z-50">
    <div class="flex items-center gap-3">
      <svg
        xmlns="http://www.w3.org/2000/svg"
        viewBox="0 0 64 64"
        fill="none"
        class="w-8 h-8 shrink-0"
        aria-hidden="true"
      >
        <defs>
          <linearGradient id="treble-header-cyan" x1="22" y1="14" x2="42" y2="24" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stop-color="#00F2FE" />
            <stop offset="100%" stop-color="#4FACFE" />
          </linearGradient>
        </defs>
        <circle cx="32" cy="32" r="25" stroke="#E2E8F0" stroke-width="2.5" />
        <path
          d="M 40.52 20.27 A 14.5 14.5 0 1 1 23.48 20.27"
          stroke="#64748B"
          stroke-opacity="0.55"
          stroke-width="1.75"
          stroke-linecap="butt"
        />
        <path
          d="M 23.90 16.77 A 17.25 17.25 0 0 1 40.10 16.77 L 37.52 21.63 A 11.75 11.75 0 0 0 26.48 21.63 Z"
          fill="url(#treble-header-cyan)"
        />
        <circle cx="32" cy="32" r="3.2" fill="#E2E8F0" />
      </svg>
      <span class="text-xl font-extrabold tracking-tight bg-gradient-to-r from-cyan-400 to-blue-500 bg-clip-text text-transparent">
        TREBLE
      </span>
    </div>

    <nav class="flex gap-2 bg-slate-950 p-1 rounded-xl border border-slate-800">
      <button
        class="flex items-center gap-2 px-5 py-2 text-sm font-semibold rounded-lg transition-all cursor-pointer"
        :class="activeTab === 'scoreboard' ? 'bg-cyan-500/15 text-cyan-400 border border-cyan-400/30' : 'text-slate-400 hover:text-slate-100 hover:bg-slate-900'"
        @click="selectTab('scoreboard')"
      >
        <Activity :size="16" />
        Scoreboard
      </button>
      <button
        class="flex items-center gap-2 px-5 py-2 text-sm font-semibold rounded-lg transition-all cursor-pointer"
        :class="activeTab === 'calibration' ? 'bg-cyan-500/15 text-cyan-400 border border-cyan-400/30' : 'text-slate-400 hover:text-slate-100 hover:bg-slate-900'"
        @click="selectTab('calibration')"
      >
        <Crosshair :size="16" />
        Calibration
      </button>
      <button
        class="flex items-center gap-2 px-5 py-2 text-sm font-semibold rounded-lg transition-all cursor-pointer"
        :class="activeTab === 'cameras' ? 'bg-cyan-500/15 text-cyan-400 border border-cyan-400/30' : 'text-slate-400 hover:text-slate-100 hover:bg-slate-900'"
        @click="selectTab('cameras')"
      >
        <Camera :size="16" />
        Cameras
      </button>
      <button
        class="flex items-center gap-2 px-5 py-2 text-sm font-semibold rounded-lg transition-all cursor-pointer"
        :class="activeTab === 'debug' ? 'bg-cyan-500/15 text-cyan-400 border border-cyan-400/30' : 'text-slate-400 hover:text-slate-100 hover:bg-slate-900'"
        @click="selectTab('debug')"
      >
        <Layers :size="16" />
        CV Debug
        <span
          v-if="debugEventCount !== undefined && debugEventCount > 0"
          class="ml-1 px-1.5 py-0.5 text-[10px] font-mono font-bold rounded-full bg-cyan-500/20 text-cyan-300 border border-cyan-400/30"
        >
          {{ debugEventCount }}
        </span>
      </button>
      <button
        class="flex items-center gap-2 px-5 py-2 text-sm font-semibold rounded-lg transition-all cursor-pointer"
        :class="activeTab === 'dataset' ? 'bg-cyan-500/15 text-cyan-400 border border-cyan-400/30' : 'text-slate-400 hover:text-slate-100 hover:bg-slate-900'"
        @click="selectTab('dataset')"
      >
        <Database :size="16" />
        Dataset
      </button>
    </nav>

    <SystemStatusBadge
      :status="systemStatus"
      :connected="isOnline"
      :system-fps="systemFps"
    />
  </header>
</template>
