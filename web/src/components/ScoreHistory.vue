<script setup lang="ts">
import { computed } from 'vue';
import { SingleDartScore, Multiplicity, Field } from '../types/service';
import { Trash2 } from 'lucide-vue-next';

const props = defineProps<{
  scores: SingleDartScore[];
}>();

const emit = defineEmits<{
  (e: 'clear'): void;
}>();

const reversedScores = computed(() => [...props.scores].reverse());

function getPoints(score: SingleDartScore): number {
  if (score.multiplicity === Multiplicity.MISS) return 0;
  const sectionVal = score.section === Field.SINGLEBULL ? 25 : score.section;
  const multVal =
    score.multiplicity === Multiplicity.SINGLE
      ? 1
      : score.multiplicity === Multiplicity.DOUBLE
      ? 2
      : score.multiplicity === Multiplicity.TREBLE
      ? 3
      : 0;
  return sectionVal * multVal;
}
</script>

<template>
  <div class="bg-slate-900 border border-slate-800 rounded-2xl p-6 shadow-xl">
    <div class="flex items-center justify-between mb-5 pb-3 border-b border-slate-800">
      <h3 class="text-lg font-bold text-slate-100 flex items-center gap-2">
        Live Score Stream
      </h3>
      <button
        v-if="scores.length > 0"
        class="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-lg text-xs font-semibold text-slate-300 bg-slate-800 hover:bg-slate-700 hover:text-white border border-slate-700 transition cursor-pointer"
        @click="emit('clear')"
      >
        <Trash2 :size="14" />
        Clear History
      </button>
    </div>

    <div v-if="scores.length === 0" class="text-center py-8 text-slate-500 text-sm">
      Waiting for dart hits... Throw a dart on the board!
    </div>

    <div v-else class="overflow-x-auto max-h-[420px] overflow-y-auto pr-1">
      <table class="w-full text-left border-collapse font-mono">
        <thead>
          <tr class="border-b border-slate-800 text-slate-400 text-xs uppercase tracking-wider">
            <th class="py-2.5 px-3">#</th>
            <th class="py-2.5 px-3">Multiplicity</th>
            <th class="py-2.5 px-3">Sector</th>
            <th class="py-2.5 px-3">Points</th>
            <th class="py-2.5 px-3">Coords (X, Y)</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-800/60 text-sm">
          <tr
            v-for="(score, index) in reversedScores"
            :key="scores.length - index"
            :class="[
              'hover:bg-slate-800/40 transition',
              index === 0 ? 'border-l-4 border-l-cyan-400 bg-cyan-500/10' :
              index === 1 ? 'border-l-4 border-l-purple-400 bg-purple-500/10' :
              index === 2 ? 'border-l-4 border-l-amber-400 bg-amber-500/10' : ''
            ]"
          >
            <td class="py-2.5 px-3">
              <span
                v-if="index === 0"
                class="px-2 py-0.5 rounded text-xs font-bold bg-cyan-500/20 text-cyan-400 border border-cyan-500/30 inline-flex items-center gap-1"
              >
                <span class="w-1.5 h-1.5 rounded-full bg-cyan-400 animate-pulse"></span>
                Dart 1
              </span>
              <span
                v-else-if="index === 1"
                class="px-2 py-0.5 rounded text-xs font-bold bg-purple-500/20 text-purple-400 border border-purple-500/30 inline-flex items-center gap-1"
              >
                <span class="w-1.5 h-1.5 rounded-full bg-purple-400"></span>
                Dart 2
              </span>
              <span
                v-else-if="index === 2"
                class="px-2 py-0.5 rounded text-xs font-bold bg-amber-500/20 text-amber-400 border border-amber-500/30 inline-flex items-center gap-1"
              >
                <span class="w-1.5 h-1.5 rounded-full bg-amber-400"></span>
                Dart 3
              </span>
              <span v-else class="text-slate-500 pl-1">
                #{{ scores.length - index }}
              </span>
            </td>
            <td class="py-2.5 px-3">
              <span
                v-if="score.multiplicity === Multiplicity.SINGLE"
                class="px-2 py-0.5 rounded text-xs font-bold bg-emerald-500/20 text-emerald-400"
              >
                SINGLE (1x)
              </span>
              <span
                v-else-if="score.multiplicity === Multiplicity.DOUBLE"
                class="px-2 py-0.5 rounded text-xs font-bold bg-blue-500/20 text-blue-400"
              >
                DOUBLE (2x)
              </span>
              <span
                v-else-if="score.multiplicity === Multiplicity.TREBLE"
                class="px-2 py-0.5 rounded text-xs font-bold bg-amber-500/20 text-amber-400"
              >
                TREBLE (3x)
              </span>
              <span
                v-else
                class="px-2 py-0.5 rounded text-xs font-bold bg-rose-500/20 text-rose-400"
              >
                MISS (0x)
              </span>
            </td>
            <td class="py-2.5 px-3 font-semibold text-slate-200">
              {{ score.section === Field.SINGLEBULL ? 'BULL' : `Field ${score.section}` }}
            </td>
            <td class="py-2.5 px-3 font-bold text-cyan-400">
              {{ getPoints(score) }} pts
            </td>
            <td class="py-2.5 px-3 text-slate-400">
              ({{ score.coords?.x.toFixed(2) ?? '0.00' }}, {{ score.coords?.y.toFixed(2) ?? '0.00' }})
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
