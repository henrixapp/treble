<script setup lang="ts">
import { computed } from 'vue';
import DartboardCanvas from '../components/DartboardCanvas.vue';
import ScoreHistory from '../components/ScoreHistory.vue';
import { SingleDartScore } from '../types/service';
import { Target } from 'lucide-vue-next';

const props = defineProps<{
  scores: SingleDartScore[];
}>();

const emit = defineEmits<{
  (e: 'clear-scores'): void;
}>();

const latestScore = computed(() => props.scores.length > 0 ? props.scores[props.scores.length - 1] : null);
</script>

<template>
  <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
    <div class="bg-slate-900 border border-slate-800 rounded-2xl p-6 shadow-xl flex flex-col items-center">
      <div class="flex items-center justify-between w-full mb-5 pb-3 border-b border-slate-800">
        <h3 class="text-lg font-bold text-slate-100 flex items-center gap-2">
          <Target class="text-cyan-400" :size="20" />
          Live 2D Dartboard Visualizer
        </h3>
        <span v-if="latestScore" class="text-sm font-bold text-cyan-400 font-mono">
          Last Hit: ({{ latestScore.coords?.x.toFixed(2) ?? '0.00' }}, {{ latestScore.coords?.y.toFixed(2) ?? '0.00' }})
        </span>
      </div>

      <DartboardCanvas :scores="scores" :width="460" :height="460" />
    </div>

    <ScoreHistory :scores="scores" @clear="emit('clear-scores')" />
  </div>
</template>
