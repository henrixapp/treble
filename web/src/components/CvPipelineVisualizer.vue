<script setup lang="ts">
import { ref, computed, watch, onMounted } from 'vue';
import { CvDebugEvent } from '../proto/service';
import { Activity, Layers, Target, Eye, Compass } from 'lucide-vue-next';

const props = defineProps<{
  events: CvDebugEvent[];
  selectedEvent: CvDebugEvent | null;
}>();

const emit = defineEmits<{
  (e: 'select-event', event: CvDebugEvent): void;
  (e: 'inspect-image', imageId: string): void;
}>();

const canvasRef = ref<HTMLCanvasElement | null>(null);

const activeEvent = computed(() => props.selectedEvent || (props.events.length > 0 ? props.events[props.events.length - 1] : null));

const confidencePercent = computed(() => activeEvent.value ? Math.round(activeEvent.value.confidence * 100) : 0);
const confidenceColor = computed(() =>
  confidencePercent.value > 80 ? '#10B981' : confidencePercent.value > 50 ? '#F59E0B' : '#EF4444'
);

function renderVisualizer() {
  const canvas = canvasRef.value;
  if (!canvas) return;

  const ctx = canvas.getContext('2d');
  if (!ctx) return;

  const width = canvas.width;
  const height = canvas.height;
  const centerX = width / 2;
  const centerY = height / 2;
  const radius = Math.min(width, height) * 0.4;

  ctx.fillStyle = '#0B0E14';
  ctx.fillRect(0, 0, width, height);

  ctx.strokeStyle = '#1E2532';
  ctx.lineWidth = 1;
  for (let x = 0; x < width; x += 40) {
    ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke();
  }
  for (let y = 0; y < height; y += 40) {
    ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke();
  }

  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.arc(centerX, centerY, radius, 0, 2 * Math.PI);
  ctx.strokeStyle = '#262E3E';
  ctx.stroke();

  ctx.beginPath();
  ctx.arc(centerX, centerY, radius * 0.63, 0, 2 * Math.PI);
  ctx.strokeStyle = '#1E2532';
  ctx.stroke();

  ctx.beginPath();
  ctx.arc(centerX, centerY, radius * 0.1, 0, 2 * Math.PI);
  ctx.strokeStyle = '#10B981';
  ctx.stroke();

  ctx.beginPath();
  ctx.arc(centerX, centerY, radius * 0.04, 0, 2 * Math.PI);
  ctx.fillStyle = '#EF4444';
  ctx.fill();

  ctx.beginPath();
  ctx.moveTo(centerX - radius - 15, centerY);
  ctx.lineTo(centerX + radius + 15, centerY);
  ctx.moveTo(centerX, centerY - radius - 15);
  ctx.lineTo(centerX, centerY + radius + 15);
  ctx.strokeStyle = 'rgba(0, 242, 254, 0.25)';
  ctx.lineWidth = 1;
  ctx.stroke();

  const ev = activeEvent.value;
  if (!ev) {
    ctx.fillStyle = '#6B7280';
    ctx.font = '13px JetBrains Mono, monospace';
    ctx.textAlign = 'center';
    ctx.fillText('Awaiting CV Debug Events...', centerX, centerY + radius + 35);
    return;
  }

  const scale = radius / 170;

  if (ev.camera_rays && ev.camera_rays.length > 0) {
    const rayColors = ['#00F2FE', '#4FACFE', '#A855F7', '#F59E0B'];

    ev.camera_rays.forEach((ray, idx) => {
      const color = rayColors[idx % rayColors.length];

      if (ray.projected_line?.a && ray.projected_line?.b) {
        const x1 = centerX + ray.projected_line.a.x * scale;
        const y1 = centerY - ray.projected_line.a.y * scale;
        const x2 = centerX + ray.projected_line.b.x * scale;
        const y2 = centerY - ray.projected_line.b.y * scale;

        ctx.beginPath();
        ctx.moveTo(x1, y1);
        ctx.lineTo(x2, y2);
        ctx.strokeStyle = color;
        ctx.lineWidth = 2;
        ctx.setLineDash([4, 4]);
        ctx.stroke();
        ctx.setLineDash([]);

        ctx.fillStyle = color;
        ctx.font = '10px JetBrains Mono, monospace';
        ctx.textAlign = 'left';
        ctx.fillText(`Cam ${ray.cam_id}`, x1 + 5, y1 - 5);
      }
    });
  }

  if (ev.board_2d_point) {
    const px = centerX + ev.board_2d_point.x * scale;
    const py = centerY - ev.board_2d_point.y * scale;

    ctx.beginPath();
    ctx.arc(px, py, 14, 0, 2 * Math.PI);
    ctx.fillStyle = 'rgba(0, 242, 254, 0.2)';
    ctx.fill();

    ctx.beginPath();
    ctx.arc(px, py, 6, 0, 2 * Math.PI);
    ctx.fillStyle = '#00F2FE';
    ctx.fill();
    ctx.strokeStyle = '#FFFFFF';
    ctx.lineWidth = 2;
    ctx.stroke();

    ctx.fillStyle = '#00F2FE';
    ctx.font = '11px JetBrains Mono, monospace';
    ctx.textAlign = 'center';
    ctx.fillText(
      `(${ev.board_2d_point.x.toFixed(1)}, ${ev.board_2d_point.y.toFixed(1)})mm`,
      px,
      py - 12
    );
  }
}

onMounted(() => {
  renderVisualizer();
});

watch(activeEvent, () => {
  renderVisualizer();
}, { deep: true });

const reversedEvents = computed(() => [...props.events].reverse());
</script>

<template>
  <div class="bg-slate-900 border border-slate-800 rounded-2xl p-6 shadow-xl">
    <div class="flex items-center justify-between mb-5 pb-3 border-b border-slate-800">
      <h3 class="text-lg font-bold text-slate-100 flex items-center gap-2">
        <Layers class="text-cyan-400" :size="20" />
        CV Pipeline Visualizer
      </h3>
      <span
        v-if="activeEvent"
        class="px-2.5 py-1 rounded bg-cyan-500/10 border border-cyan-500/30 text-cyan-400 text-xs font-semibold font-mono"
      >
        Stage: {{ activeEvent.stage_name || 'triangulation' }}
      </span>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 items-start">
      <!-- Visualizer Canvas & Metrics -->
      <div class="flex flex-col gap-4">
        <div class="flex justify-center items-center bg-black rounded-xl overflow-hidden border border-slate-800 relative">
          <canvas ref="canvasRef" :width="420" :height="420" class="max-w-full h-auto block" />
        </div>

        <div v-if="activeEvent" class="bg-slate-950 p-4 rounded-xl border border-slate-800 flex flex-col gap-3">
          <!-- Confidence -->
          <div>
            <div class="flex justify-between text-xs text-slate-400 mb-1.5">
              <span class="flex items-center gap-1.5">
                <Activity :size="13" :style="{ color: confidenceColor }" />
                Triangulation Confidence
              </span>
              <span class="font-bold font-mono" :style="{ color: confidenceColor }">
                {{ confidencePercent }}%
              </span>
            </div>
            <div class="h-1.5 w-full bg-slate-800 rounded-full overflow-hidden">
              <div
                class="h-full transition-all duration-300"
                :style="{ width: `${confidencePercent}%`, background: confidenceColor }"
              />
            </div>
          </div>

          <!-- Points -->
          <div class="grid grid-cols-2 gap-3 text-xs font-mono">
            <div class="bg-slate-900 p-2.5 rounded-lg border border-slate-800">
              <div class="text-slate-500 text-[11px] mb-1">
                <Compass :size="11" class="inline mr-1" />
                3D World (x, y, z)
              </div>
              <div class="text-cyan-400 font-semibold">
                {{
                  activeEvent.calculated_3d_point
                    ? `${activeEvent.calculated_3d_point.x.toFixed(1)}, ${activeEvent.calculated_3d_point.y.toFixed(1)}${(activeEvent.calculated_3d_point as any).z !== undefined ? `, ${(activeEvent.calculated_3d_point as any).z.toFixed(1)}` : ''}`
                    : 'N/A'
                }}
              </div>
            </div>

            <div class="bg-slate-900 p-2.5 rounded-lg border border-slate-800">
              <div class="text-slate-500 text-[11px] mb-1">
                <Target :size="11" class="inline mr-1" />
                2D Board (x, y)
              </div>
              <div class="text-emerald-400 font-semibold">
                {{
                  activeEvent.board_2d_point
                    ? `${activeEvent.board_2d_point.x.toFixed(1)}, ${activeEvent.board_2d_point.y.toFixed(1)}`
                    : 'N/A'
                }}
              </div>
            </div>
          </div>

          <!-- Debug Frame Inspector Button -->
          <button
            v-if="activeEvent.debug_image_id"
            class="inline-flex items-center justify-center gap-2 w-full py-2 px-4 rounded-lg font-bold text-xs bg-gradient-to-r from-cyan-400 to-blue-500 text-slate-950 hover:opacity-90 transition cursor-pointer mt-1"
            @click="emit('inspect-image', activeEvent.debug_image_id)"
          >
            <Eye :size="15" />
            Inspect Debug Frame ({{ activeEvent.debug_image_id.slice(0, 8) }}...)
          </button>
        </div>

        <div v-else class="bg-slate-950 p-6 rounded-xl text-center text-slate-500 text-sm border border-slate-800">
          No CV debug events streamed yet.
        </div>
      </div>

      <!-- Debug Event History -->
      <div>
        <div class="flex items-center justify-between mb-3 text-xs font-semibold text-slate-400">
          <span>Recent Debug Stream Events ({{ events.length }})</span>
        </div>

        <div class="flex flex-col gap-2 max-h-[480px] overflow-y-auto pr-1">
          <div
            v-if="events.length === 0"
            class="p-8 text-center text-slate-500 text-xs border border-dashed border-slate-800 rounded-xl"
          >
            Waiting for stream events from gRPC backend...
          </div>

          <div
            v-for="(ev, i) in reversedEvents"
            :key="ev.event_id || i"
            class="p-3 rounded-lg border text-xs cursor-pointer transition"
            :class="activeEvent?.event_id === ev.event_id ? 'bg-cyan-500/10 border-cyan-400' : 'bg-slate-950 border-slate-800 hover:bg-slate-800/40'"
            @click="emit('select-event', ev)"
          >
            <div class="flex justify-between items-center mb-1.5">
              <span class="font-bold text-cyan-400 font-mono">
                {{ ev.stage_name || 'triangulation' }}
              </span>
              <span class="text-[11px] text-slate-500 font-mono">
                {{ new Date(Number(ev.timestamp_ms)).toLocaleTimeString() }}
              </span>
            </div>

            <div class="flex gap-3 text-slate-400 font-mono text-[11px]">
              <span>Rays: <strong class="text-slate-200">{{ ev.camera_rays.length }}</strong></span>
              <span>
                Conf:
                <strong :class="ev.confidence > 0.7 ? 'text-emerald-400' : 'text-amber-400'">
                  {{ Math.round(ev.confidence * 100) }}%
                </strong>
              </span>
              <span v-if="ev.debug_image_id" class="text-blue-400 inline-flex items-center gap-1">
                <Eye :size="11" /> Frame
              </span>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
