import { useState, useEffect } from 'react';
import { trebleClient } from '../client';
import { SystemStatus } from '../proto/service';

export interface UseStreamSystemStatusResult {
  status: SystemStatus | null;
  connected: boolean;
  systemFps: number;
}

export function useStreamSystemStatus(): UseStreamSystemStatusResult {
  const [status, setStatus] = useState<SystemStatus | null>(null);
  const [connected, setConnected] = useState<boolean>(false);

  useEffect(() => {
    const unsubscribe = trebleClient.streamSystemStatus(
      (newStatus) => {
        setStatus(newStatus);
      },
      (isConnected) => {
        setConnected(isConnected);
      }
    );

    return () => unsubscribe();
  }, []);

  const systemFps = status?.system_fps ?? 0;

  return { status, connected, systemFps };
}
