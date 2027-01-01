import { test, expect } from '../fixtures.js';
import { openApp, reloadApp, gotoTab, tapScrolled, storedData } from '../helpers.js';

test('logging a brew deducts bean stock, updates the month and persists', async ({ page }) => {
  await openApp(page);
  const initial = await storedData(page);
  await expect(page.getByRole('group', { name: /Gayo Natural/ })).toHaveAttribute('aria-label', /70 g left/);

  await page.getByRole('button', { name: 'Log a Brew' }).click();
  await expect(page.getByRole('button', { name: 'Save brew · Rp10.000' })).toBeVisible();
  await page.getByRole('button', { name: 'AeroPress', exact: true }).click();
  await tapScrolled(page, page.getByRole('button', { name: 'Filter +Rp500' }));
  await expect(page.getByRole('button', { name: 'Save brew · Rp10.500' })).toBeVisible();
  await tapScrolled(page, page.getByRole('button', { name: 'Save brew · Rp10.500' }));

  await expect(page.getByText('Time for a brew.')).toBeVisible();
  await expect(page.getByText('Rp76.500')).toBeVisible();
  await expect(page.getByRole('group', { name: /Gayo Natural/ })).toHaveAttribute('aria-label', /60 g left/);
  await expect(page.getByRole('group', { name: /Gayo Natural/ })).toHaveAttribute('aria-label', /6 servings/);

  await gotoTab(page, 'Journal');
  await page.getByRole('button', { name: 'Timeline', exact: true }).click();
  await expect(page.getByRole('button', { name: /Gayo Natural.*AeroPress.*Rp10\.500/ })).toBeVisible();

  await reloadApp(page);
  await expect(page.getByText('Rp76.500')).toBeVisible();
  await expect(page.getByRole('group', { name: /Gayo Natural/ })).toHaveAttribute('aria-label', /60 g left/);

  const { raw, data } = await storedData(page);
  expect(raw).toContain('AeroPress');
  expect(data.entries).toHaveLength(initial.data.entries.length + 1);
  expect(data.entries[0]).toMatchObject({
    kind: 'brew',
    title: 'Gayo Natural',
    method: 'AeroPress',
    price: 10500,
    extras: ['Filter'],
  });
});
