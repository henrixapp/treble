import { ref, watch, Ref } from 'vue';
import { trebleClient } from '../client';

export interface UseDebugImageResult {
  imageUrl: Ref<string | null>;
  loading: Ref<boolean>;
  error: Ref<string | null>;
}

export function useDebugImage(imageId: Ref<string | null | undefined>): UseDebugImageResult {
  const imageUrl = ref<string | null>(null);
  const loading = ref<boolean>(false);
  const error = ref<string | null>(null);
  let createdUrl: string | null = null;

  const cleanup = () => {
    if (createdUrl) {
      URL.revokeObjectURL(createdUrl);
      createdUrl = null;
    }
  };

  watch(
    imageId,
    (newId) => {
      cleanup();
      if (!newId) {
        imageUrl.value = null;
        loading.value = false;
        error.value = null;
        return;
      }

      loading.value = true;
      error.value = null;

      trebleClient
        .getDebugImage(newId)
        .then((res) => {
          if (res.image && res.image.data && res.image.data.length > 0) {
            const encoding = res.image.encoding || 'jpeg';
            const mimeType = encoding === 'png' ? 'image/png' : 'image/jpeg';

            if (typeof res.image.data === 'string') {
              imageUrl.value = `data:${mimeType};base64,${res.image.data}`;
            } else {
              const blob = new Blob([res.image.data as unknown as BlobPart], { type: mimeType });
              createdUrl = URL.createObjectURL(blob);
              imageUrl.value = createdUrl;
            }
            error.value = null;
          } else {
            error.value = `No image data returned for ID: ${newId}`;
            imageUrl.value = null;
          }
        })
        .catch((err) => {
          console.error('Failed to fetch debug image:', err);
          error.value = err.message || 'Failed to fetch debug image';
          imageUrl.value = null;
        })
        .finally(() => {
          loading.value = false;
        });
    },
    { immediate: true }
  );

  return { imageUrl, loading, error };
}
