import { expect } from '@playwright/test';

/// Flutter web only exposes its accessibility tree after the hidden
/// "Enable accessibility" button is activated. Playwright then drives the
/// app through flt-semantics roles and labels, the same tree screen readers use.
export async function enableSemantics(page) {
  await page.waitForSelector('flt-semantics-placeholder', { timeout: 30_000 });
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
}

export async function openApp(page) {
  await page.goto('/', { waitUntil: 'domcontentloaded' });
  await enableSemantics(page);
  await expect(page.getByText('Time for a brew.')).toBeVisible({ timeout: 20_000 });
}

export async function reloadApp(page) {
  await page.reload({ waitUntil: 'domcontentloaded' });
  await enableSemantics(page);
  await expect(page.getByText('Time for a brew.')).toBeVisible({ timeout: 20_000 });
}

export function navButton(page, name) {
  return page.getByRole('button', { name: new RegExp(`^${name}(, selected)?$`) });
}

export async function gotoTab(page, name) {
  await navButton(page, name).click();
  await page.waitForTimeout(400);
}

/// Flutter paints its own scroll views, so Playwright cannot scroll a semantics
/// node into view with scrollIntoViewIfNeeded(). Wheel over the canvas instead.
export async function scrollIntoView(page, locator, { top = 80, bottom = 830, tries = 20 } = {}) {
  await locator.waitFor({ state: 'attached', timeout: 15_000 });
  const vp = page.viewportSize();
  const maxBottom = Math.min(bottom, vp.height - 100);
  for (let i = 0; i < tries; i++) {
    const box = await locator.boundingBox().catch(() => null);
    if (box && box.y >= top && box.y + box.height <= maxBottom) return box;
    const down = !box || box.y + box.height > maxBottom;
    const gap = box ? (down ? box.y + box.height - maxBottom : top - box.y) + 60 : 300;
    const delta = Math.max(160, Math.min(420, gap));
    await page.mouse.move(vp.width / 2, vp.height / 2);
    await page.mouse.wheel(0, down ? delta : -delta);
    await page.waitForTimeout(260);
  }
  throw new Error(`could not scroll ${await locator.toString()} into view`);
}

export async function tapScrolled(page, locator) {
  await scrollIntoView(page, locator);
  await locator.click();
  await page.waitForTimeout(300);
}

/// Text fields expose DOM mirrors with data-semantics-role="text-field" while
/// semantics is on. Order follows the screen layout (top to bottom, left to right).
export function textFields(page) {
  return page.locator('input[data-semantics-role="text-field"], textarea[data-semantics-role="text-field"]');
}

/// Types like a user: click the field, select all, type. Filling the DOM mirror
/// directly races the Flutter rebuild and sometimes leaves the controller stale.
export async function fillField(page, index, value) {
  const field = textFields(page).nth(index);
  const box = await scrollIntoView(page, field);
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await page.waitForTimeout(180);
  await page.keyboard.press(process.platform === 'darwin' ? 'Meta+A' : 'Control+A');
  await page.waitForTimeout(60);
  await page.keyboard.type(value, { delay: 10 });
  await page.waitForTimeout(280);
}

/// Reads the persisted AppStore payload from shared_preferences on the web.
export function storedData(page) {
  return page.evaluate(() => {
    const raw = localStorage.getItem('flutter.brewlog-v1');
    if (!raw) return null;
    const first = JSON.parse(raw);
    const data = typeof first === 'string' ? JSON.parse(first) : first;
    return { raw, data };
  });
}
