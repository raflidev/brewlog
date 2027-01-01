import { test, expect } from '../fixtures.js';
import {
  openApp,
  gotoTab,
  tapScrolled,
  fillField,
  pasteInto,
  clickCenter,
  storedData,
} from '../helpers.js';

test('wide screens cap the app column at 430 px and centre it', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await openApp(page);

  const brew = await page.getByRole('button', { name: 'Log a Brew' }).boundingBox();
  const beans = await page.getByRole('button', { name: 'Add Coffee Beans' }).boundingBox();
  const home = await page.getByRole('button', { name: /^Home(, selected)?$/ }).boundingBox();

  const left = (1280 - 430) / 2;
  for (const box of [brew, beans, home]) {
    expect(box.x).toBeGreaterThanOrEqual(left);
    expect(box.x + box.width).toBeLessThanOrEqual(left + 430);
  }
  // 20 px page padding inside the centred column, not flushed to the screen edge.
  expect(brew.x).toBeGreaterThan(left + 10);
  expect(beans.x).toBeGreaterThan(left + 10);
});
