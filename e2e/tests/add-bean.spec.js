import { test, expect } from '../fixtures.js';
import { openApp, gotoTab, tapScrolled, fillField, storedData } from '../helpers.js';

test('adding a bag of beans updates the shelf and persists', async ({ page }) => {
  await openApp(page);
  const initial = await storedData(page);
  await expect(page.getByText('5 active')).toBeVisible();

  await page.getByRole('button', { name: 'Add Coffee Beans' }).click();
  await expect(page.getByRole('button', { name: 'Add to inventory' })).toBeVisible();
  await fillField(page, 0, 'Flores Bajawa');
  await tapScrolled(page, page.getByRole('button', { name: 'Add to inventory' }));

  await expect(page.getByText('Time for a brew.')).toBeVisible();
  await expect(page.getByText('6 active')).toBeVisible();
  await expect(page.getByRole('group', { name: /Flores Bajawa/ })).toHaveAttribute('aria-label', /100 g left/);

  const { data } = await storedData(page);
  expect(data.beans).toHaveLength(initial.data.beans.length + 1);
  expect(data.beans[0]).toMatchObject({ name: 'Flores Bajawa', remainingG: 100, weightG: 100 });

  await gotoTab(page, 'Beans');
  await expect(page.getByText('Flores Bajawa').first()).toBeVisible();
});
