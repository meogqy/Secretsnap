import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'
import { fileURLToPath, URL } from 'node:url'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const apiBase = env.VITE_API_BASE ?? '/api'

  return {
    plugins: [vue()],
    // Use relative asset URLs so the same bundle can be served at
    // /admin/ or /pricing/ without vite having to know the prefix.
    // The caddy file_server / FastAPI StaticFiles mount always uses
    // the same dist, but the browser resolves './assets/X.js'
    // relative to whatever URL it's currently on.
    base: './',
    resolve: {
      alias: {
        '@': fileURLToPath(new URL('./src', import.meta.url))
      }
    },
    css: {
      preprocessorOptions: {
        scss: {
          additionalData: `@use "@/styles/variables.scss" as *;`
        }
      }
    },
    server: {
      port: 5173,
      host: '127.0.0.1',
      proxy: {
        // Dev: talk to the FastAPI on 8800
        '/api': {
          target: 'http://127.0.0.1:8800',
          changeOrigin: true
        }
      }
    },
    build: {
      outDir: 'dist',
      sourcemap: false,
      chunkSizeWarningLimit: 800,
      rollupOptions: {
        output: {
          manualChunks: {
            'vue-vendor': ['vue', 'vue-router', 'pinia'],
            'element-vendor': ['element-plus', '@element-plus/icons-vue'],
            'echarts-vendor': ['echarts', 'vue-echarts']
          }
        }
      }
    },
    define: {
      __VITE_API_BASE__: JSON.stringify(apiBase)
    }
  }
})
