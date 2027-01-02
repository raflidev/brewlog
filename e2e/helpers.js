import { expect } from '@playwright/test';
import { seedPayload } from './seed.js';

/// Flutter web only exposes its accessibility tree after the hidden
/// "Enable accessibility" button is activated. Playwright then drives the
/// app through flt-semantics roles and labels, the same tree screen readers use.
export async function enableSemantics(page) {
  await page.waitForSelector('flt-semantics-placeholder', { timeout: 30_000 });
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
}

export async function openApp(page) {
  await page.goto('/', { waitUntil: 'domcontentloaded' });
  // The app starts empty and asks for a name/email; seed the demo payload this suite drives.
  const seeded = JSON.stringify(JSON.stringify(seedPayload()));
  await page.evaluate((value) => localStorage.setItem('flutter.brewlog-v1', value), seeded);
  await page.reload({ waitUntil: 'domcontentloaded' });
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
  const maxBottom = Math.min(bottom, vp.height - 8);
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

export async function tapScrolled(page, locator, opts = {}) {
  await scrollIntoView(page, locator, opts);
  await locator.click();
  await page.waitForTimeout(300);
}

/// Raw pointer click at the centre. Needed when a Flutter semantics overlay
/// intercepts locator.click() even though the user-visible target is clear.
export async function clickCenter(page, locator, opts = {}) {
  const box = await scrollIntoView(page, locator, opts);
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await page.waitForTimeout(300);
}

/// Text fields expose DOM mirrors with data-semantics-role="text-field" while
/// semantics is on. Only needed for fields without a semantic label.
export function textFields(page) {
  return page.locator('input[data-semantics-role="text-field"], textarea[data-semantics-role="text-field"]');
}

export const selectAllKey = process.platform === 'darwin' ? 'Meta+A' : 'Control+A';
export const pasteKey = process.platform === 'darwin' ? 'Meta+V' : 'Control+V';

/// Types like a user: click the field, select all, type. Filling the DOM mirror
/// directly races the Flutter rebuild and sometimes leaves the controller stale.
export async function typeInto(page, locator, value, opts = {}) {
  const box = await scrollIntoView(page, locator, opts);
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await page.waitForTimeout(180);
  await page.keyboard.press(selectAllKey);
  await page.waitForTimeout(60);
  await page.keyboard.type(value, { delay: 10 });
  await page.waitForTimeout(280);
}

/// Labeled AppTextField; the accessible name comes from its visible label.
export async function fillField(page, label, value, opts = {}) {
  await typeInto(page, page.getByRole('textbox', { name: label }), value, opts);
}

/// Empties the field that currently has focus.
export async function clearFocusedField(page) {
  await page.keyboard.press(selectAllKey);
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(300);
}

/// Pastes the current clipboard contents into a field.
export async function pasteInto(page, locator, opts = {}) {
  const box = await scrollIntoView(page, locator, opts);
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await page.waitForTimeout(200);
  await page.keyboard.press(pasteKey);
  await page.waitForTimeout(400);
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

/// Mirrors lib/fmt.dart rp(): rounded, grouped with dots, prefix Rp.
export function rp(n) {
  const s = Math.round(Math.abs(n)).toString();
  let out = '';
  for (let i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 === 0) out += '.';
    out += s[i];
  }
  return `${n < 0 ? '-' : ''}Rp${out}`;
}

/// Mirrors monthSummary() in lib/fmt.dart for the current month.
export function monthSummary(data, now = new Date()) {
  const list = data.entries.filter((e) => {
    const d = new Date(e.at);
    return d.getFullYear() === now.getFullYear() && d.getMonth() === now.getMonth();
  });
  const home = list.filter((e) => e.kind === 'brew');
  const cafe = list.filter((e) => e.kind === 'cafe');
  const homeCost = home.reduce((s, e) => s + e.price, 0);
  const cafeCost = cafe.reduce((s, e) => s + e.price, 0);
  const cups = home.length + cafe.reduce((n, e) => n + (e.qty ?? 1), 0);
  const total = homeCost + cafeCost;
  return { list, home, cafe, homeCost, cafeCost, total, cups, avgPerCup: cups > 0 ? total / cups : 0 };
}

export function activeBeans(data) {
  return data.beans.filter((b) => !b.archived);
}

/// Mirrors Bean.costPerCup as a rounded rupiah amount.
export function costPerCup(bean) {
  return bean.weightG > 0 ? Math.round((bean.price / bean.weightG) * bean.doseG) : 0;
}

export function escapeRegExp(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}
