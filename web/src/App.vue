<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue';
import Header, { TabType } from './components/Header.vue';
import ScoreboardView from './views/ScoreboardView.vue';
import CalibrationView from './views/CalibrationView.vue';
import CamerasView from './views/CamerasView.vue';
import DatasetReviewView from './views/DatasetReviewView.vue';
import CvPipelineVisualizer from './components/CvPipelineVisualizer.vue';
import DebugFrameViewer from './components/DebugFrameViewer.vue';
import { SingleDartScore, CvDebugEvent, DebugImageInfo } from './types/service';
import { trebleClient } from './client';
import { useStreamSystemStatus } from './composables/useStreamSystemStatus';
import { useStreamCvDebug } from './composables/useStreamCvDebug';

const activeTab = ref<TabType>('scoreboard');
const scores = ref<SingleDartScore[]>([]);

const { status, connected: systemConnected, systemFps } = useStreamSystemStatus();
const { debugEvents, connected: cvConnected } = useStreamCvDebug();

const selectedCvEvent = ref<CvDebugEvent | null>(null);
const inspectedEvent = ref<CvDebugEvent | null>(null);
const inspectedImages = ref<DebugImageInfo[] | null>(null);
const inspectedImageId = ref<string | null>(null);

let unsubscribeScores: (() => void) | null = null;

onMounted(() => {
  unsubscribeScores = trebleClient.streamScores((newScore) => {
    scores.value.push(newScore);
  });
});

onUnmounted(() => {
  if (unsubscribeScores) unsubscribeScores();
});

function handleClearScores() {
  scores.value = [];
}
</script>

<template>
  <div class="min-h-screen bg-slate-950 text-slate-100 font-sans flex flex-col">
    <Header
      :active-tab="activeTab"
      :is-online="systemConnected"
      :system-status="status"
      :system-fps="systemFps"
      :debug-event-count="debugEvents.length"
      @update:active-tab="activeTab = $event"
    />

    <main
      class="flex-1 p-6 mx-auto w-full"
      :class="activeTab === 'dataset' ? 'max-w-[1800px]' : 'max-w-7xl'"
    >
      <ScoreboardView
        v-if="activeTab === 'scoreboard'"
        :scores="scores"
        @clear-scores="handleClearScores"
      />
      <CalibrationView v-else-if="activeTab === 'calibration'" />
      <CamerasView v-else-if="activeTab === 'cameras'" />
      <DatasetReviewView v-else-if="activeTab === 'dataset'" />
      <CvPipelineVisualizer
        v-else-if="activeTab === 'debug'"
        :events="debugEvents"
        :selected-event="selectedCvEvent"
        :is-connected="cvConnected"
        @select-event="selectedCvEvent = $event"
        @inspect-event="inspectedEvent = $event; inspectedImages = null"
        @inspect-image="inspectedImageId = $event"
      />
    </main>

    <DebugFrameViewer
      :event="inspectedEvent"
      :images="inspectedImages || undefined"
      :image-id="inspectedImageId"
      @close="inspectedEvent = null; inspectedImages = null; inspectedImageId = null"
    />
  </div>
</template>
