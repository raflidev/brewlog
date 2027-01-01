import { test, expect } from '../fixtures.js';
import { openApp, gotoTab, storedData, monthSummary, activeBeans, rp, escapeRegExp } from '../helpers.js';

test('home dashboard renders seeded data and every tab works', async ({ page }) => {
  await openApp(page);
  const { data } = await storedData(page);
  const sum = monthSummary(data);
  const beans = activeBeans(data);
  const first = beans[0];

  await expect(page.getByText('Time for a brew.')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Log a Brew' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Log a Café' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Add Coffee Beans' })).toBeVisible();
  await expect(page.getByText(rp(sum.total))).toBeVisible();
  await expect(page.getByText(`${rp(sum.avgPerCup)} / cup`)).toBeVisible();
  await expect(page.getByRole('group', { name: new RegExp(escapeRegExp(first.name)) })).toHaveAttribute(
    'aria-label',
    new RegExp(`${Math.round(first.remainingG)} g left`),
  );

  await gotoTab(page, 'Beans');
  await expect(page.getByRole('button', { name: 'Search beans' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Add coffee beans' })).toBeVisible();
  await expect(page.getByRole('button', { name: `Active ${beans.length}` })).toBeVisible();
  await expect(page.getByRole('button', { name: `Archived ${data.beans.length - beans.length}` })).toBeVisible();
  await expect(page.getByText(first.name).first()).toBeVisible();

  await gotoTab(page, 'Journal');
  for (const tab of ['Stickers', 'Timeline', 'Photo grid', 'Carousel', 'Calendar']) {
    await expect(page.getByRole('button', { name: tab, exact: true })).toBeVisible();
  }
  await page.getByRole('button', { name: 'Timeline', exact: true }).click();
  await expect(page.getByText(/Swipe to favorite or delete/)).toBeVisible();
  await page.getByRole('button', { name: 'Calendar', exact: true }).click();
  await expect(page.getByRole('button', { name: 'Previous month' })).toBeVisible();
  await page.getByRole('button', { name: 'Photo grid', exact: true }).click();
  await expect(page.getByText(/MOMENTS/)).toBeVisible();

  await gotoTab(page, 'Insights');
  await expect(page.getByText('Coffee, in numbers.')).toBeVisible();
  await expect(page.getByText('What you spent, what you drank, and what staying in saved you.')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Previous month' })).toBeVisible();

  await gotoTab(page, 'Home');
  await expect(page.getByText('Time for a brew.')).toBeVisible();
});
