import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

const allowedHostsFromEnv = (process.env.VITE_ALLOWED_HOSTS ?? '')
  .split(',')
  .map((host) => host.trim())
  .filter(Boolean)

const allowedHosts = [
  'localhost',
  '127.0.0.1',
  'charolette-faddier-arturo.ngrok-free.dev',
  '.ngrok-free.dev',
  ...allowedHostsFromEnv,
]

// https://vite.dev/config/
const disableHmr = (process.env.VITE_DISABLE_HMR ?? '1') === '1'

export default defineConfig({
  plugins: [react()],
  server: {
    host: '0.0.0.0',
    allowedHosts,
    hmr: disableHmr ? false : undefined,
  },
})
