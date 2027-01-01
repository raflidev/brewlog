import { test, expect } from '../fixtures.js';
import { openApp, gotoTab, tapScrolled, fillField, storedData, monthSummary, rp } from '../helpers.js';

test('logging a café updates spend and appears in the journal timeline', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);
  const before = monthSummary(initial);
  const price = 30000;

  await expect(page.getByText(rp(before.total))).toBeVisible();

  await page.getByRole('button', { name: 'Log a Café' }).click();
  await expect(page.getByRole('button', { name: `Save to journal · ${rp(25000)}` })).toBeVisible();

  await fillField(page, 'Price', String(price));
  await expect(page.getByRole('button', { name: `Save to journal · ${rp(price)}` })).toBeVisible();
  await fillField(page, 'Drink name', 'Es Kopi Susu');
  await expect(page.getByText('Es Kopi Susu', { exact: true })).toBeVisible();
  await fillField(page, 'Café name', 'Warung Kopi');
  await fillField(page, 'Location (optional)', 'Bandung');

  await tapScrolled(page, page.getByRole('button', { name: `Save to journal · ${rp(price)}` }));
  await expect(page.getByText('Time for a brew.')).toBeVisible();
  await expect(page.getByText(rp(before.total + price))).toBeVisible();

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
    price,
  });
});
