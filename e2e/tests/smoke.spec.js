import { test, expect } from '../fixtures.js';
import { openApp, gotoTab } from '../helpers.js';

test('home dashboard renders seeded data and every tab works', async ({ page }) => {
  await openApp(page);

  await expect(page.getByText('Time for a brew.')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Log a Brew' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Log a Café' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Add Coffee Beans' })).toBeVisible();
  await expect(page.getByText('Rp66.000')).toBeVisible();
  await expect(page.getByRole('group', { name: /Gayo Natural/ })).toHaveAttribute('aria-label', /70 g left/);

  await gotoTab(page, 'Beans');
  await expect(page.getByRole('button', { name: 'Search beans' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Add coffee beans' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Active 5' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Archived 1' })).toBeVisible();
  await expect(page.getByText('Gayo Natural').first()).toBeVisible();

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
