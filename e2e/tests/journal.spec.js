import { test, expect } from '../fixtures.js';
import {
  openApp,
  gotoTab,
  textFields,
  typeInto,
  clearFocusedField,
  clickCenter,
  scrollIntoView,
  storedData,
} from '../helpers.js';

test('journal filters, search and swipe-to-delete with undo', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);
  const total = initial.entries.length;
  const homeCount = initial.entries.filter((e) => e.kind === 'brew').length;
  const cafeCount = initial.entries.filter((e) => e.kind === 'cafe').length;
  const favCount = initial.entries.filter((e) => e.favorite).length;

  await gotoTab(page, 'Journal');
  await page.getByRole('button', { name: 'Timeline', exact: true }).click();
  await expect(page.getByText(`${total} shown`)).toBeVisible();

  await page.getByRole('button', { name: 'Home Brew', exact: true }).click();
  await expect(page.getByText(`${homeCount} shown`)).toBeVisible();
  await page.getByRole('button', { name: 'Café', exact: true }).click();
  await expect(page.getByText(`${cafeCount} shown`)).toBeVisible();
  await page.getByRole('button', { name: 'Favorites', exact: true }).click();
  await expect(page.getByText(`${favCount} shown`)).toBeVisible();
  await page.getByRole('button', { name: 'All Coffee', exact: true }).click();
  await expect(page.getByText(`${total} shown`)).toBeVisible();

  const beanNames = new Map(initial.beans.map((b) => [b.id, b.name]));
  const query = 'kintamani';
  const matches = initial.entries.filter((e) =>
    `${e.title} ${e.cafe ?? ''} ${beanNames.get(e.beanId) ?? ''}`.toLowerCase().includes(query),
  ).length;
  expect(matches).toBeGreaterThan(0);

  await page.getByRole('button', { name: 'Search', exact: true }).click();
  const searchField = textFields(page).first();
  await typeInto(page, searchField, 'Kintamani');
  await expect(page.getByText(`${matches} shown`)).toBeVisible();
  await clearFocusedField(page);
  await expect(page.getByText(`${total} shown`)).toBeVisible();

  const row = page.getByRole('button', { name: /^(HOME BREW|CAFÉ) / }).first();
  await expect(row).toBeVisible();
  const box = await row.boundingBox();
  const y = box.y + box.height / 2;
  await page.mouse.move(box.x + box.width * 0.85, y);
  await page.mouse.down();
  for (let i = 1; i <= 12; i++) {
    await page.mouse.move(box.x + box.width * (0.85 - 0.07 * i), y, { steps: 2 });
    await page.waitForTimeout(15);
  }
  await page.mouse.up();

  await expect(page.getByRole('button', { name: 'Undo', exact: true })).toBeVisible();
  await expect.poll(async () => (await storedData(page)).data.entries.length).toBe(total - 1);
  await page.getByRole('button', { name: 'Undo', exact: true }).click();
  await expect.poll(async () => (await storedData(page)).data.entries.length).toBe(total);
});

test('entry detail favorites the cup and sticker studio saves a composition', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);
  const favBefore = initial.entries.filter((e) => e.favorite).length;

  await gotoTab(page, 'Journal');
  await page.getByRole('button', { name: 'Timeline', exact: true }).click();
  await page.getByRole('button', { name: /^(HOME BREW|CAFÉ) / }).first().click();

  await expect(page.getByRole('button', { name: 'Log again', exact: true })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Make sticker ↗', exact: true })).toBeVisible();

  await page.getByRole('button', { name: 'Favorite', exact: true }).last().click();
  await expect(page.getByText('Favorited', { exact: true })).toBeVisible();
  await expect
    .poll(async () => (await storedData(page)).data.entries.filter((e) => e.favorite).length)
    .toBe(favBefore + 1);

  await page.getByRole('button', { name: 'Make sticker ↗', exact: true }).click();
  await expect(page.getByRole('button', { name: 'Save & make sticker', exact: true })).toBeVisible();
  await page.getByRole('button', { name: 'Save & make sticker', exact: true }).click();

  const save = page.getByRole('button', { name: 'Save composition', exact: true });
  await expect(save).toBeVisible();
  await scrollIntoView(page, save, { bottom: 925 });
  await clickCenter(page, save, { bottom: 925 });
  await expect(page.getByText(/Sticker composition saved to/)).toBeVisible();
});
