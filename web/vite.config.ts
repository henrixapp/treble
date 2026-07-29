import { defineConfig } from 'vite';
import vue from '@vitejs/plugin-vue';
import tailwindcss from '@tailwindcss/vite';

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [vue(), tailwindcss()],
  server: {
    port: 3000,
    proxy: {
      '/app.henrix.treble.server.TrebleService': {
        target: 'http://localhost:8080', // Nginx gRPC-Web proxy
        changeOrigin: true,
      },
    },
  },
});
