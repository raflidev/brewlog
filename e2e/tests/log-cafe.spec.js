import { test, expect } from '../fixtures.js';
import { openApp, gotoTab, tapScrolled, fillField, storedData } from '../helpers.js';

test('logging a café updates spend and appears in the journal timeline', async ({ page }) => {
  await openApp(page);
  await expect(page.getByText('Rp66.000')).toBeVisible();

  await page.getByRole('button', { name: 'Log a Café' }).click();
  await expect(page.getByRole('button', { name: 'Save to journal · Rp25.000' })).toBeVisible();

  await fillField(page, 0, '30000');
  await expect(page.getByRole('button', { name: 'Save to journal · Rp30.000' })).toBeVisible();
  await fillField(page, 1, 'Es Kopi Susu');
  await expect(page.getByText('Es Kopi Susu', { exact: true })).toBeVisible();
  await fillField(page, 2, 'Warung Kopi');
  await fillField(page, 3, 'Bandung');

  await tapScrolled(page, page.getByRole('button', { name: 'Save to journal · Rp30.000' }));
  await expect(page.getByText('Time for a brew.')).toBeVisible();
  await expect(page.getByText('Rp96.000')).toBeVisible();

  await gotoTab(page, 'Journal');
  await page.getByRole('button', { name: 'Timeline', exact: true }).click();
  await expect(page.getByRole('button', { name: /Es Kopi Susu/ })).toBeVisible();
  await expect(page.getByRole('button', { name: /Warung Kopi/ })).toBeVisible();

  const { data } = await storedData(page);
  expect(data.entries[0]).toMatchObject({
    kind: 'cafe',
    title: 'Es Kopi Susu',
    cafe: 'Warung Kopi',
    location: 'Bandung',
    price: 30000,
  });
});
