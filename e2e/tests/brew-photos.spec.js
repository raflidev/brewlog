import { test, expect } from '../fixtures.js';
import {
  openApp,
  reloadApp,
  gotoTab,
  tapScrolled,
  storedData,
  activeBeans,
  costPerCup,
  rp,
  scrollIntoView,
} from '../helpers.js';

const PHOTO_1 = 'assets/brew-photo-1.jpg';
const PHOTO_2 = 'assets/brew-photo-2.jpg';
const JPEG_PREFIX = 'data:image/jpeg;base64,';

async function pickFiles(page, trigger, files) {
  const [chooser] = await Promise.all([page.waitForEvent('filechooser', { timeout: 15_000 }), trigger()]);
  await chooser.setFiles(files);
}

async function openNewBrew(page, method) {
  await page.getByRole('button', { name: 'Log a Brew' }).click();
  await expect(page.getByText('Log a brew')).toBeVisible();
  await page.getByRole('button', { name: method, exact: true }).click();
}

async function openBrewFromJournal(page, method) {
  await gotoTab(page, 'Journal');
  await page.getByRole('button', { name: 'Timeline', exact: true }).click();
  // Today's list collapses to two rows; a brew logged early in the day sits
  // behind the "more entries today" card.
  const more = page.getByRole('button', { name: /more entr(y|ies) today/ }).first();
  const collapsed = await more
    .waitFor({ state: 'visible', timeout: 3000 })
    .then(() => true)
    .catch(() => false);
  if (collapsed) {
    await more.click();
    await page.waitForTimeout(400);
  }
  await page.getByRole('button', { name: new RegExp(method) }).first().click();
}

test('a brew saved without a photo can get photos added later and keeps them after reload', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);
  const bean = activeBeans(initial)[0];
  const cost = costPerCup(bean);

  await openNewBrew(page, 'Custom');
  const addButton = page.getByRole('button', { name: 'Add photos' });
  await scrollIntoView(page, addButton);
  await expect(page.getByText('No photos yet. You can also add them after saving.')).toBeVisible();
  await tapScrolled(page, page.getByRole('button', { name: `Save brew · ${rp(cost)}` }));

  await expect(page.getByText('Time for a brew.')).toBeVisible();
  let stored = (await storedData(page)).data;
  const saved = stored.entries[0];
  expect(saved).toMatchObject({ kind: 'brew', beanId: bean.id, method: 'Custom', photos: [] });

  await openBrewFromJournal(page, 'Custom');

  await expect(page.getByText('No photos yet — add one any time.')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Add photos' })).toBeVisible();

  await pickFiles(page, () => page.getByRole('button', { name: 'Add photos' }).click(), PHOTO_1);
  await expect.poll(async () => (await storedData(page)).data.entries.find((e) => e.id === saved.id)?.photos?.length).toBe(1);
  stored = (await storedData(page)).data;
  const added = stored.entries.find((e) => e.id === saved.id).photos[0];
  expect(added.startsWith(JPEG_PREFIX)).toBe(true);

  await expect(page.getByText('1 photo', { exact: true })).toBeVisible();
  await expect(page.getByLabel('Photo 1')).toBeVisible();
  await expect(page.getByRole('button', { name: 'Remove photo 1' })).toBeVisible();

  await reloadApp(page);
  const afterReload = (await storedData(page)).data.entries.find((e) => e.id === saved.id);
  expect(afterReload.photos).toEqual([added]);

  await openBrewFromJournal(page, 'Custom');
  await expect(page.getByText('1 photo', { exact: true })).toBeVisible();
  await expect(page.getByLabel('Photo 1')).toBeVisible();

  await tapScrolled(page, page.getByRole('button', { name: 'Make sticker ↗' }));
  await expect(page.getByRole('button', { name: 'Save & make sticker' })).toBeVisible();
  await page.getByRole('button', { name: 'Close' }).click();
  await page.getByRole('button', { name: 'Back' }).click();

  await page.getByRole('button', { name: 'Photo grid', exact: true }).click();
  await expect(page.getByText(/MOMENTS/)).toBeVisible();
  await page.getByRole('button', { name: 'Stickers', exact: true }).click();
  await expect(page.getByText(/STICKER TRAY/)).toBeVisible();
});

test('photos can be attached at log time, then a gallery is edited after saving', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);
  const bean = activeBeans(initial)[0];
  const cost = costPerCup(bean);

  await openNewBrew(page, 'Custom');
  const addButton = page.getByRole('button', { name: 'Add photos' });
  await scrollIntoView(page, addButton);
  await pickFiles(page, () => addButton.click(), [PHOTO_1, PHOTO_2]);
  await expect(page.getByRole('button', { name: /^Remove photo/ })).toHaveCount(2);

  await page.getByRole('button', { name: 'Remove photo 1' }).click();
  await expect(page.getByRole('button', { name: /^Remove photo/ })).toHaveCount(1);

  await tapScrolled(page, page.getByRole('button', { name: `Save brew · ${rp(cost)}` }));
  await expect(page.getByText('Time for a brew.')).toBeVisible();
  let stored = (await storedData(page)).data;
  const saved = stored.entries[0];
  expect(saved.method).toBe('Custom');
  expect(saved.photos).toHaveLength(1);
  expect(saved.photos[0].startsWith(JPEG_PREFIX)).toBe(true);
  const kept = saved.photos[0];

  await openBrewFromJournal(page, 'Custom');
  await expect(page.getByText('1 photo', { exact: true })).toBeVisible();
  await expect(page.getByLabel('Photo 1')).toBeVisible();

  await pickFiles(page, () => page.getByRole('button', { name: 'Add photos' }).click(), PHOTO_1);
  await expect.poll(async () => (await storedData(page)).data.entries.find((e) => e.id === saved.id)?.photos?.length).toBe(2);
  await expect(page.getByText('2 photos', { exact: true })).toBeVisible();
  await expect(page.getByLabel('Photo 2')).toBeVisible();

  await page.getByRole('button', { name: 'Remove photo 1' }).click();
  await expect.poll(async () => (await storedData(page)).data.entries.find((e) => e.id === saved.id)?.photos?.length).toBe(1);
  stored = (await storedData(page)).data;
  expect(stored.entries.find((e) => e.id === saved.id).photos[0]).not.toBe(kept);
  await expect(page.getByText('1 photo', { exact: true })).toBeVisible();
  await expect(page.getByLabel('Photo 2')).toHaveCount(0);

  await reloadApp(page);
  const persisted = (await storedData(page)).data.entries.find((e) => e.id === saved.id);
  expect(persisted.photos).toHaveLength(1);
  expect(persisted.photos[0].startsWith(JPEG_PREFIX)).toBe(true);
  await openBrewFromJournal(page, 'Custom');
  await expect(page.getByText('1 photo', { exact: true })).toBeVisible();
  await expect(page.getByLabel('Photo 1')).toBeVisible();
});
