import { defineConfig } from '@playwright/test'

export default defineConfig({
  use: { baseURL: 'http://localhost:5173' },
  projects: [
    // API simulada: não precisa do backend no ar.
    { name: 'mock', testDir: './e2e/mock' },
    // API real: precisa do backend em http://localhost:8000 com filmes cadastrados.
    { name: 'real', testDir: './e2e/real' },
  ],
  webServer: {
    command: 'npm run dev -- --strictPort',
    url: 'http://localhost:5173',
    reuseExistingServer: !process.env.CI,
  },
})
