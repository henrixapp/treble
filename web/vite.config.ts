import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    port: 3000,
    proxy: {
      '/app.henrix.treble.server.TrebleService': {
        target: 'http://localhost:8080', // Envoy / Nginx gRPC-Web proxy
        changeOrigin: true,
      },
    },
  },
});
