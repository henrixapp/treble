/**
 * Converts a Uint8Array or string into a base64 string safely without exceeding maximum stack size.
 */
export function uint8ArrayToBase64(data: Uint8Array | string): string {
  if (typeof data === 'string') {
    return data;
  }
  let binary = '';
  const len = data.byteLength;
  const CHUNK_SIZE = 8192;
  for (let i = 0; i < len; i += CHUNK_SIZE) {
    const chunk = data.subarray(i, i + CHUNK_SIZE);
    binary += String.fromCharCode.apply(null, Array.from(chunk));
  }
  return btoa(binary);
}

/**
 * Helper to construct a data URL (data:image/<encoding>;base64,<data>) safely.
 */
export function imageToDataUrl(
  image?: { data?: Uint8Array | string; encoding?: string } | null
): string | null {
  if (!image || !image.data || image.data.length === 0) return null;
  const base64 = uint8ArrayToBase64(image.data);
  const encoding = image.encoding || 'jpeg';
  return `data:image/${encoding};base64,${base64}`;
}
