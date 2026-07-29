import { useState, useEffect } from 'react';
import { trebleClient } from '../client';

export interface UseDebugImageResult {
  imageUrl: string | null;
  loading: boolean;
  error: string | null;
}

export function useDebugImage(imageId: string | null | undefined): UseDebugImageResult {
  const [imageUrl, setImageUrl] = useState<string | null>(null);
  const [loading, setLoading] = useState<boolean>(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!imageId) {
      setImageUrl(null);
      setLoading(false);
      setError(null);
      return;
    }

    let isMounted = true;
    let createdUrl: string | null = null;

    setLoading(true);
    setError(null);

    trebleClient
      .getDebugImage(imageId)
      .then((res) => {
        if (!isMounted) return;

        if (res.image && res.image.data && res.image.data.length > 0) {
          const encoding = res.image.encoding || 'jpeg';
          const mimeType = encoding === 'png' ? 'image/png' : 'image/jpeg';

          if (typeof res.image.data === 'string') {
            setImageUrl(`data:${mimeType};base64,${res.image.data}`);
          } else {
            const blob = new Blob([res.image.data as unknown as BlobPart], { type: mimeType });
            createdUrl = URL.createObjectURL(blob);
            setImageUrl(createdUrl);
          }
          setError(null);
        } else {
          setError(`No image data returned for ID: ${imageId}`);
          setImageUrl(null);
        }
      })
      .catch((err) => {
        if (!isMounted) return;
        console.error('Failed to fetch debug image:', err);
        setError(err.message || 'Failed to fetch debug image');
        setImageUrl(null);
      })
      .finally(() => {
        if (isMounted) {
          setLoading(false);
        }
      });

    return () => {
      isMounted = false;
      if (createdUrl) {
        URL.revokeObjectURL(createdUrl);
      }
    };
  }, [imageId]);

  return { imageUrl, loading, error };
}
