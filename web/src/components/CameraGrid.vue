<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue';
import { trebleClient } from '../client';
import { Camera, RefreshCw } from 'lucide-vue-next';
import { imageToDataUrl } from '../utils/imageUtils';

const camIds = ref<string[]>(['1-1.2', '1-1.3', '1-1.4', '1-1.5']);
const images = ref<Record<string, string>>({});
const loading = ref<boolean>(false);
let intervalTimer: ReturnType<typeof setInterval> | null = null;

async function loadCameraList() {
  try {
    const list = await trebleClient.listCameras();
    if (list && list.length > 0) {
      camIds.value = list.map((c) => c.cam_id);
    }
  } catch (e) {
    console.warn('Failed to load camera list for grid', e);
  }
}

async function fetchCameraImages() {
  if (loading.value) return;
  loading.value = true;
  const newImages: Record<string, string> = {};

  await Promise.all(
    camIds.value.map(async (id) => {
      try {
        const res = await trebleClient.getCameraPicture(id);
        const url = imageToDataUrl(res.image);
        if (url) {
          newImages[id] = url;
        }
      } catch (e) {
        console.warn(`Failed to fetch picture for camera ${id}`, e);
      }
    })
  );

  images.value = newImages;
  loading.value = false;
}

onMounted(async () => {
  await loadCameraList();
  fetchCameraImages();
  intervalTimer = setInterval(fetchCameraImages, 3000);
});

onUnmounted(() => {
  if (intervalTimer) clearInterval(intervalTimer);
});
</script>

<template>
  <div class="bg-slate-900 border border-slate-800 rounded-2xl p-6 shadow-xl">
    <div class="flex items-center justify-between mb-5 pb-3 border-b border-slate-800">
      <h3 class="text-lg font-bold text-slate-100 flex items-center gap-2">
        <Camera class="text-cyan-400" :size="20" />
        Multi-Camera Grid & Diagnostic Feed
      </h3>
      <button
        class="inline-flex items-center gap-2 px-4 py-2 rounded-lg text-xs font-semibold text-slate-200 bg-slate-800 hover:bg-slate-700 border border-slate-700 transition cursor-pointer disabled:opacity-50"
        :disabled="loading"
        @click="fetchCameraImages"
      >
        <RefreshCw :size="16" :class="{ 'spin-icon': loading }" />
        Refresh Feeds
      </button>
    </div>

    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
      <div
        v-for="id in camIds"
        :key="id"
        class="bg-slate-950 rounded-xl p-4 border border-slate-800"
      >
        <div class="flex items-center justify-between mb-3 text-sm font-semibold">
          <span class="text-slate-300">Camera Slot: {{ id }}</span>
          <span
            class="text-xs font-bold px-2 py-0.5 rounded"
            :class="images[id] ? 'bg-emerald-500/20 text-emerald-400' : 'bg-slate-800 text-slate-500'"
          >
            {{ images[id] ? 'ACTIVE' : 'NO FRAME' }}
          </span>
        </div>

        <div class="flex items-center justify-center bg-black rounded-lg overflow-hidden border border-slate-800 h-64 relative">
          <img
            v-if="images[id]"
            :src="images[id]"
            :alt="`Camera ${id}`"
            class="w-full h-full object-contain"
          />
          <div v-else class="text-slate-500 text-xs">
            Camera {{ id }} frame unavailable
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
