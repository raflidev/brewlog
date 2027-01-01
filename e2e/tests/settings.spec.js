import { test, expect } from '../fixtures.js';
import {
  openApp,
  reloadApp,
  tapScrolled,
  fillField,
  pasteInto,
  clickCenter,
  storedData,
} from '../helpers.js';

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
  await expect(page.getByText(/Backup disalin/).first()).toBeVisible();

  const backup = JSON.parse(await page.evaluate(() => navigator.clipboard.readText()));
  expect(backup.schemaVersion).toBe(2);
  expect(backup.settings.theme).toBe('dark');
  expect(backup.entries).toHaveLength(initial.data.entries.length);
  expect(backup.beans).toHaveLength(initial.data.beans.length);
});

test('profile edit, restore from backup and CSV export round-trip', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);

  await page.getByRole('button', { name: 'Settings' }).click();

  await page.getByRole('button', { name: 'Edit profile', exact: true }).click();
  await fillField(page, 'Name', 'Raka Barista', { bottom: 925 });
  await fillField(page, 'Email', 'raka@example.com', { bottom: 925 });
  await tapScrolled(page, page.getByRole('button', { name: 'Save profile', exact: true }), { bottom: 925 });
  await expect(page.getByText('Raka Barista')).toBeVisible();
  expect((await storedData(page)).data.settings).toMatchObject({ name: 'Raka Barista', email: 'raka@example.com' });

  await tapScrolled(page, page.getByText('Backup data'));
  await expect(page.getByText(/Backup disalin/).first()).toBeVisible();
  const backupJson = await page.evaluate(() => navigator.clipboard.readText());
  expect(JSON.parse(backupJson).settings.name).toBe('Raka Barista');

  await tapScrolled(page, page.getByRole('button', { name: 'Edit profile', exact: true }));
  await fillField(page, 'Name', 'Temporary Name', { bottom: 925 });
  await tapScrolled(page, page.getByRole('button', { name: 'Save profile', exact: true }), { bottom: 925 });
  await expect.poll(async () => (await storedData(page)).data.settings.name).toBe('Temporary Name');

  await page.evaluate((text) => navigator.clipboard.writeText(text), backupJson);
  await tapScrolled(page, page.getByText('Pulihkan dari backup'));
  const restoreField = page.locator('textarea[data-semantics-role="text-field"]');
  await expect(restoreField).toBeVisible();
  await pasteInto(page, restoreField, { bottom: 925 });
  await clickCenter(page, page.getByRole('button', { name: 'Pulihkan', exact: true }), { bottom: 925 });

  await expect.poll(async () => (await storedData(page)).data.settings.name).toBe('Raka Barista');
  const restored = (await storedData(page)).data;
  expect(restored.entries).toHaveLength(initial.entries.length);
  expect(restored.beans).toHaveLength(initial.beans.length);

  await tapScrolled(page, page.getByText('Export coffee journal'));
  await expect(page.getByText(/Copied \d+ entries as CSV/).first()).toBeVisible();
  const csv = await page.evaluate(() => navigator.clipboard.readText());
  const lines = csv.split('\n');
  expect(lines[0]).toBe('date,time,kind,title,cafe,bean,cups,dose_g,price,rating,notes');
  expect(lines).toHaveLength(initial.entries.length + 1);
});
