import { ref, computed, onMounted, onUnmounted, Ref, ComputedRef } from 'vue';
import { trebleClient } from '../client';
import { SystemStatus } from '../proto/service';

export interface UseStreamSystemStatusResult {
  status: Ref<SystemStatus | null>;
  connected: Ref<boolean>;
  systemFps: ComputedRef<number>;
}

export function useStreamSystemStatus(): UseStreamSystemStatusResult {
  const status = ref<SystemStatus | null>(null);
  const connected = ref<boolean>(false);
  let unsubscribe: (() => void) | null = null;

  onMounted(() => {
    unsubscribe = trebleClient.streamSystemStatus(
      (newStatus) => {
        status.value = newStatus;
      },
      (isConnected) => {
        connected.value = isConnected;
      }
    );
  });

  onUnmounted(() => {
    if (unsubscribe) unsubscribe();
  });

  const systemFps = computed(() => status.value?.system_fps ?? 0);

  return { status, connected, systemFps };
}
