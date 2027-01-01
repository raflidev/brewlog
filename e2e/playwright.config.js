import { defineConfig, devices } from '@playwright/test';

const PORT = Number(process.env.PORT || 8088);
const baseURL = process.env.BASE_URL || `http://127.0.0.1:${PORT}`;

export default defineConfig({
  testDir: './tests',
  outputDir: '../build/e2e/test-results',
  timeout: 60_000,
  expect: { timeout: 10_000 },
  fullyParallel: false,
  workers: 1,
  reporter: [['list']],
  use: {
    baseURL,
    viewport: { width: 430, height: 932 },
    deviceScaleFactor: 2,
    serviceWorkers: 'block',
    screenshot: 'on',
    trace: 'retain-on-failure',
  },
  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'], viewport: { width: 430, height: 932 }, deviceScaleFactor: 2 },
    },
  ],
  webServer: process.env.BASE_URL
    ? undefined
    : {
        command: `node e2e/serve.mjs`,
        cwd: '..',
        env: { PORT: String(PORT), HOST: '127.0.0.1' },
        url: baseURL,
        reuseExistingServer: !process.env.CI,
        timeout: 30_000,
      },
});
