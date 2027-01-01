import { test, expect } from '../fixtures.js';
import { openApp, reloadApp, tapScrolled, storedData } from '../helpers.js';

test.use({ permissions: ['clipboard-read', 'clipboard-write'] });

test('appearance choice persists and Backup data copies restorable JSON', async ({ page }) => {
  await openApp(page);
  const initial = await storedData(page);

  await page.getByRole('button', { name: 'Settings' }).click();
  await expect(page.getByRole('button', { name: 'Dark', exact: true })).toBeVisible();
  await page.getByRole('button', { name: 'Dark', exact: true }).click();
  await expect.poll(async () => (await storedData(page))?.data?.settings?.theme).toBe('dark');

  await reloadApp(page);
  await expect(page.getByText('Time for a brew.')).toBeVisible();
  expect((await storedData(page)).data.settings.theme).toBe('dark');

  await page.getByRole('button', { name: 'Settings' }).click();
  await tapScrolled(page, page.getByText('Backup data'));
  await expect(page.getByText(/Backup disalin/)).toBeVisible();

  const backup = JSON.parse(await page.evaluate(() => navigator.clipboard.readText()));
  expect(backup.schemaVersion).toBe(2);
  expect(backup.settings.theme).toBe('dark');
  expect(backup.entries).toHaveLength(initial.data.entries.length);
  expect(backup.beans).toHaveLength(initial.data.beans.length);
});
