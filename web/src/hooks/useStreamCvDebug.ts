import { useState, useEffect } from 'react';
import { trebleClient } from '../client';
import { CvDebugEvent, StreamCvDebugRequest } from '../proto/service';

export interface UseStreamCvDebugResult {
  debugEvents: CvDebugEvent[];
  connected: boolean;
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
  const [debugEvents, setDebugEvents] = useState<CvDebugEvent[]>([]);
  const [connected, setConnected] = useState<boolean>(false);

  useEffect(() => {
    const unsubscribe = trebleClient.streamCvDebug(
      request,
      (event) => {
        setDebugEvents((prev) => {
          const next = [...prev, event];
          if (next.length > maxEvents) {
            return next.slice(next.length - maxEvents);
          }
          return next;
        });
      },
      (isConnected) => {
        setConnected(isConnected);
      }
    );

    return () => unsubscribe();
  }, [request.include_motion_events, request.include_triangulation, maxEvents]);

  const clearEvents = () => setDebugEvents([]);

  return { debugEvents, connected, clearEvents };
}
