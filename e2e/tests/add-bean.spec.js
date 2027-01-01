import { test, expect } from '../fixtures.js';
import { openApp, gotoTab, tapScrolled, fillField, storedData, activeBeans } from '../helpers.js';

test('adding a bag of beans updates the shelf and persists', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);
  const activeBefore = activeBeans(initial).length;
  await expect(page.getByText(`${activeBefore} active`)).toBeVisible();

  await page.getByRole('button', { name: 'Add Coffee Beans' }).click();
  await expect(page.getByRole('button', { name: 'Add to inventory' })).toBeVisible();
  await fillField(page, 'Coffee name', 'Flores Bajawa');
  await tapScrolled(page, page.getByRole('button', { name: 'Add to inventory' }));

  await expect(page.getByText('Time for a brew.')).toBeVisible();
  await expect(page.getByText(`${activeBefore + 1} active`)).toBeVisible();
  await expect(page.getByRole('group', { name: /Flores Bajawa/ })).toHaveAttribute('aria-label', /100 g left/);

  const { data } = await storedData(page);
  expect(data.beans).toHaveLength(initial.beans.length + 1);
  expect(data.beans[0]).toMatchObject({ name: 'Flores Bajawa', remainingG: 100, weightG: 100 });

  await gotoTab(page, 'Beans');
  await expect(page.getByText('Flores Bajawa').first()).toBeVisible();
});
