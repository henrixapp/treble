<script setup lang="ts">
import { Target, Crosshair, Camera, Activity, Layers, Database } from 'lucide-vue-next';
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
      <Target class="w-8 h-8 text-cyan-400" />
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
