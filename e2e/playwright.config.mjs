import { defineConfig } from '@playwright/test';

// En la computadora de desarrollo se usa el Chrome instalado
// (E2E_CANAL=chrome). En CI se usa el Chromium que instala Playwright.
const canal = process.env.E2E_CANAL || undefined;

export default defineConfig({
  testDir: './tests',
  timeout: 90_000,
  expect: { timeout: 10_000 },
  fullyParallel: false,
  workers: 1,
  retries: process.env.CI ? 1 : 0,
  reporter: [['list'], ['html', { open: 'never', outputFolder: 'reporte' }]],
  use: {
    baseURL: 'http://127.0.0.1:7357',
    channel: canal,
    viewport: { width: 1280, height: 860 },
    locale: 'es-EC',
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
  },
  // Dos orígenes con la misma compilación para comprobar el aislamiento.
  webServer: [7357, 7358].map((puerto) => ({
    command: `node servidor.mjs ${puerto}`,
    url: `http://127.0.0.1:${puerto}/`,
    reuseExistingServer: !process.env.CI,
  })),
});
