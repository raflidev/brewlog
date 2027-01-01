import { test, expect } from '../fixtures.js';
import {
  openApp,
  reloadApp,
  gotoTab,
  tapScrolled,
  storedData,
  monthSummary,
  activeBeans,
  costPerCup,
  rp,
  escapeRegExp,
} from '../helpers.js';

test('logging a brew deducts bean stock, updates the month and persists', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);
  const bean = activeBeans(initial)[0];
  const dose = bean.doseG;
  const baseCost = costPerCup(bean);
  const cost = baseCost + 500;
  const before = monthSummary(initial);
  const left = bean.remainingG - dose;
  const beanGroup = page.getByRole('group', { name: new RegExp(escapeRegExp(bean.name)) });

  await expect(beanGroup).toHaveAttribute('aria-label', new RegExp(`${Math.round(bean.remainingG)} g left`));

  await page.getByRole('button', { name: 'Log a Brew' }).click();
  await expect(page.getByRole('button', { name: `Save brew · ${rp(baseCost)}` })).toBeVisible();
  await page.getByRole('button', { name: 'AeroPress', exact: true }).click();
  await tapScrolled(page, page.getByRole('button', { name: 'Filter +Rp500' }));
  await expect(page.getByRole('button', { name: `Save brew · ${rp(cost)}` })).toBeVisible();
  await tapScrolled(page, page.getByRole('button', { name: `Save brew · ${rp(cost)}` }));

  await expect(page.getByText('Time for a brew.')).toBeVisible();
  await expect(page.getByText(rp(before.total + cost))).toBeVisible();
  await expect(beanGroup).toHaveAttribute('aria-label', new RegExp(`${Math.round(left)} g left`));
  await expect(beanGroup).toHaveAttribute('aria-label', new RegExp(`${Math.floor(left / dose)} servings`));

  await gotoTab(page, 'Journal');
  await page.getByRole('button', { name: 'Timeline', exact: true }).click();
  await expect(
    page.getByRole('button', { name: new RegExp(`${escapeRegExp(bean.name)}.*AeroPress.*${escapeRegExp(rp(cost))}`) }),
  ).toBeVisible();

  await reloadApp(page);
  await expect(page.getByText(rp(before.total + cost))).toBeVisible();
  await expect(beanGroup).toHaveAttribute('aria-label', new RegExp(`${Math.round(left)} g left`));

  const { raw, data } = await storedData(page);
  expect(raw).toContain('AeroPress');
  expect(data.entries).toHaveLength(initial.entries.length + 1);
  expect(data.entries[0]).toMatchObject({
    kind: 'brew',
    beanId: bean.id,
    title: bean.name,
    method: 'AeroPress',
    price: cost,
    extras: ['Filter'],
  });
});

test('choosing another bean while logging a brew deducts that bag instead', async ({ page }) => {
  await openApp(page);
  const { data: initial } = await storedData(page);
  const [first, second] = activeBeans(initial);
  const cost = costPerCup(second);

  await page.getByRole('button', { name: 'Log a Brew' }).click();
  await expect(
    page.getByRole('button', { name: new RegExp(`${escapeRegExp(first.name)}`) }),
  ).toBeVisible();

  await page.getByRole('button', { name: new RegExp(`${escapeRegExp(first.name)}`) }).click();
  await expect(page.getByText('Choose a bean')).toBeVisible();
  await page.getByRole('button', { name: new RegExp(escapeRegExp(second.name)) }).click();

  await expect(page.getByRole('button', { name: new RegExp(escapeRegExp(second.name)) })).toBeVisible();
  await expect(page.getByRole('button', { name: new RegExp(`${Math.round(second.remainingG)} g left`) })).toBeVisible();
  const save = page.getByRole('button', { name: `Save brew · ${rp(cost)}` });
  await expect(save).toBeVisible();
  await tapScrolled(page, save);

  await expect(page.getByText('Time for a brew.')).toBeVisible();
  const { data } = await storedData(page);
  const firstAfter = data.beans.find((b) => b.id === first.id);
  const secondAfter = data.beans.find((b) => b.id === second.id);
  expect(firstAfter.remainingG).toBe(first.remainingG);
  expect(secondAfter.remainingG).toBeCloseTo(second.remainingG - second.doseG);
  expect(data.entries[0]).toMatchObject({
    kind: 'brew',
    beanId: second.id,
    title: second.name,
    method: 'V60',
    price: cost,
  });
});
