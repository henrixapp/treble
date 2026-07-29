<script setup lang="ts">
import { toRef, onMounted, onUnmounted } from 'vue';
import { useDebugImage } from '../composables/useDebugImage';
import { X, Image as ImageIcon, Download, RefreshCw, AlertCircle } from 'lucide-vue-next';

const props = defineProps<{
  imageId: string | null;
  title?: string;
}>();

const emit = defineEmits<{
  (e: 'close'): void;
}>();

const imageIdRef = toRef(props, 'imageId');
const { imageUrl, loading, error } = useDebugImage(imageIdRef);

function handleKeyDown(e: KeyboardEvent) {
  if (e.key === 'Escape' && props.imageId) {
    emit('close');
  }
}

onMounted(() => {
  window.addEventListener('keydown', handleKeyDown);
});

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeyDown);
});

function handleDownload() {
  if (!imageUrl.value || !props.imageId) return;
  const a = document.createElement('a');
  a.href = imageUrl.value;
  a.download = `debug_frame_${props.imageId}.jpg`;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
}
</script>

<template>
  <div
    v-if="imageId"
    class="fixed inset-0 bg-black/85 backdrop-blur-md z-[1000] flex items-center justify-center p-6"
    @click="emit('close')"
  >
    <div
      class="bg-slate-900 border border-slate-800 rounded-2xl max-w-4xl w-full max-h-[90vh] flex flex-col shadow-2xl overflow-hidden"
      @click.stop
    >
      <!-- Modal Header -->
      <div class="flex items-center justify-between px-5 py-4 border-b border-slate-800 bg-slate-950/50">
        <div class="flex items-center gap-2.5">
          <ImageIcon :size="20" class="text-cyan-400" />
          <div>
            <h3 class="text-base font-bold text-slate-100">
              {{ title || 'CV Debug Frame Inspection' }}
            </h3>
            <span class="text-xs font-mono text-slate-500">
              ID: {{ imageId }}
            </span>
          </div>
        </div>

        <div class="flex items-center gap-2">
          <button
            v-if="imageUrl"
            class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold bg-slate-800 hover:bg-slate-700 text-slate-200 border border-slate-700 transition cursor-pointer"
            title="Download Debug Frame"
            @click="handleDownload"
          >
            <Download :size="15" />
            Download
          </button>
          <button
            class="p-1.5 rounded-lg text-slate-400 hover:text-slate-100 hover:bg-slate-800 transition cursor-pointer"
            @click="emit('close')"
          >
            <X :size="20" />
          </button>
        </div>
      </div>

      <!-- Modal Body / Image View -->
      <div class="p-6 flex items-center justify-center min-h-[350px] bg-black relative overflow-auto">
        <div v-if="loading" class="flex flex-col items-center gap-3 text-cyan-400">
          <RefreshCw :size="32" class="spin-icon" />
          <span class="text-xs font-mono">
            Fetching debug image payload via gRPC...
          </span>
        </div>

        <div v-else-if="error" class="flex flex-col items-center gap-3 text-rose-500 text-center p-8">
          <AlertCircle :size="36" />
          <div>
            <h4 class="text-sm font-semibold mb-1">
              Image Fetch Error
            </h4>
            <p class="text-xs text-slate-400">{{ error }}</p>
          </div>
        </div>

        <img
          v-else-if="imageUrl"
          :src="imageUrl"
          :alt="`Debug Frame ${imageId}`"
          class="max-w-full max-h-[70vh] object-contain rounded-lg shadow-2xl"
        />
      </div>
    </div>
  </div>
</template>
