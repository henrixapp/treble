<script setup lang="ts">
import { ref } from 'vue';
import { CameraAnalysisData } from '../proto/service';

const props = withDefaults(
  defineProps<{
    src: string;
    alt: string;
    analysis?: CameraAnalysisData;
    showOverlay: boolean;
    magnifierEnabled: boolean;
    magnifierZoom: number;
    loupeSize?: number;
  }>(),
  {
    analysis: undefined,
    loupeSize: 180,
  }
);

const emit = defineEmits<{
  (e: 'click'): void;
}>();

const containerRef = ref<HTMLElement | null>(null);
const loupe = ref({
  active: false,
  x: 0,
  y: 0,
  w: 0,
  h: 0,
});

function handleMouseMove(e: MouseEvent) {
  if (!props.magnifierEnabled || !props.src || !containerRef.value) {
    if (loupe.value.active) loupe.value.active = false;
    return;
  }
  const rect = containerRef.value.getBoundingClientRect();
  if (rect.width <= 0 || rect.height <= 0) return;
  loupe.value = {
    active: true,
    x: e.clientX - rect.left,
    y: e.clientY - rect.top,
    w: rect.width,
    h: rect.height,
  };
}

function handleMouseLeave() {
  loupe.value.active = false;
}
</script>

<template>
  <div
    ref="containerRef"
    class="relative bg-black aspect-video overflow-hidden select-none"
    :class="magnifierEnabled ? 'cursor-crosshair' : 'cursor-zoom-in'"
    @mousemove="handleMouseMove"
    @mouseleave="handleMouseLeave"
    @click="emit('click')"
  >
    <img
      v-if="src"
      :src="src"
      :alt="alt"
      class="w-full h-full object-contain pointer-events-none"
      draggable="false"
    />
    <div
      v-else
      class="w-full h-full flex items-center justify-center text-xs text-slate-500 font-mono"
    >
      No frame available
    </div>

    <svg
      v-if="showOverlay && analysis"
      viewBox="0 0 1280 720"
      class="absolute inset-0 w-full h-full pointer-events-none"
    >
      <line
        v-for="(wire, idx) in analysis.projected_wires"
        :key="`w-${idx}`"
        :x1="wire.a?.x ?? 0"
        :y1="wire.a?.y ?? 0"
        :x2="wire.b?.x ?? 0"
        :y2="wire.b?.y ?? 0"
        stroke="rgba(34,211,238,0.35)"
        stroke-width="1.5"
      />
      <line
        v-if="analysis.detected_dart_line"
        :x1="analysis.detected_dart_line.a?.x ?? 0"
        :y1="analysis.detected_dart_line.a?.y ?? 0"
        :x2="analysis.detected_dart_line.b?.x ?? 0"
        :y2="analysis.detected_dart_line.b?.y ?? 0"
        stroke="#10b981"
        stroke-width="3"
      />
    </svg>

    <!-- Magnifier Loupe -->
    <div
      v-if="magnifierEnabled && src && loupe.active"
      class="absolute rounded-full border-2 border-cyan-400 shadow-[0_0_24px_rgba(6,182,212,0.45)] overflow-hidden pointer-events-none bg-black z-20"
      :style="{
        width: `${loupeSize}px`,
        height: `${loupeSize}px`,
        left: `${loupe.x - loupeSize / 2}px`,
        top: `${loupe.y - loupeSize / 2}px`,
      }"
    >
      <div
        class="absolute max-w-none"
        :style="{
          width: `${loupe.w * magnifierZoom}px`,
          height: `${loupe.h * magnifierZoom}px`,
          left: `${loupeSize / 2 - loupe.x * magnifierZoom}px`,
          top: `${loupeSize / 2 - loupe.y * magnifierZoom}px`,
        }"
      >
        <img
          :src="src"
          :alt="`${alt} magnified`"
          class="w-full h-full object-contain"
          draggable="false"
        />
        <svg
          v-if="showOverlay && analysis"
          viewBox="0 0 1280 720"
          class="absolute inset-0 w-full h-full"
        >
          <line
            v-for="(wire, idx) in analysis.projected_wires"
            :key="`mw-${idx}`"
            :x1="wire.a?.x ?? 0"
            :y1="wire.a?.y ?? 0"
            :x2="wire.b?.x ?? 0"
            :y2="wire.b?.y ?? 0"
            stroke="rgba(34,211,238,0.45)"
            stroke-width="1.5"
          />
          <line
            v-if="analysis.detected_dart_line"
            :x1="analysis.detected_dart_line.a?.x ?? 0"
            :y1="analysis.detected_dart_line.a?.y ?? 0"
            :x2="analysis.detected_dart_line.b?.x ?? 0"
            :y2="analysis.detected_dart_line.b?.y ?? 0"
            stroke="#10b981"
            stroke-width="3"
          />
        </svg>
      </div>

      <!-- Crosshair -->
      <div class="absolute inset-0 pointer-events-none flex items-center justify-center">
        <div class="w-full h-px bg-cyan-400/40" />
      </div>
      <div class="absolute inset-0 pointer-events-none flex items-center justify-center">
        <div class="h-full w-px bg-cyan-400/40" />
      </div>
      <div
        class="absolute bottom-1.5 left-1/2 -translate-x-1/2 px-1.5 py-0.5 rounded bg-slate-950/90 border border-cyan-500/50 text-[10px] font-mono font-bold text-cyan-300"
      >
        {{ magnifierZoom }}x
      </div>
    </div>
  </div>
</template>
