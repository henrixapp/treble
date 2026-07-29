import { ref, onMounted, onUnmounted, Ref } from 'vue';
import { trebleClient } from '../client';
import { CvDebugEvent, StreamCvDebugRequest } from '../proto/service';

export interface UseStreamCvDebugResult {
  debugEvents: Ref<CvDebugEvent[]>;
  connected: Ref<boolean>;
  clearEvents: () => void;
}

const DEFAULT_REQUEST: StreamCvDebugRequest = {
  include_motion_events: true,
  include_triangulation: true,
};

export function useStreamCvDebug(
  request: StreamCvDebugRequest = DEFAULT_REQUEST,
  maxEvents: number = 50
): UseStreamCvDebugResult {
  const debugEvents = ref<CvDebugEvent[]>([]);
  const connected = ref<boolean>(false);
  let unsubscribe: (() => void) | null = null;

  onMounted(() => {
    unsubscribe = trebleClient.streamCvDebug(
      request,
      (event) => {
        debugEvents.value.push(event);
        if (debugEvents.value.length > maxEvents) {
          debugEvents.value = debugEvents.value.slice(debugEvents.value.length - maxEvents);
        }
      },
      (isConnected) => {
        connected.value = isConnected;
      }
    );
  });

  onUnmounted(() => {
    if (unsubscribe) unsubscribe();
  });

  const clearEvents = () => {
    debugEvents.value = [];
  };

  return { debugEvents, connected, clearEvents };
}
