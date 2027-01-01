import { test as base, expect } from '@playwright/test';

// Fails a test if the Flutter web app logs an error or throws while it runs.
export const test = base.extend({
  page: async ({ page }, use) => {
    const errors = [];
    page.on('pageerror', (e) => errors.push(`pageerror: ${e.message}`));
    page.on('console', (m) => {
      if (m.type() === 'error') errors.push(`console.error: ${m.text()}`);
    });
    await use(page);
    expect(errors, 'browser errors during the test').toEqual([]);
  },
});

export { expect };
