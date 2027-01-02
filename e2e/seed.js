// Deterministic demo payload for the local Playwright suite. The app itself starts empty and
// asks for a name/email on first run; these tests seed storage directly before loading the page.

const pad = (n) => String(n).padStart(2, '0');

function localIso(date) {
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}:00`;
}

function localDate(date) {
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

export function seedPayload(now = new Date()) {
  const at = (daysAgo, h, m = 0) => new Date(now.getFullYear(), now.getMonth(), now.getDate() - daysAgo, h, m);
  const ago = (days) => localDate(new Date(now.getFullYear(), now.getMonth(), now.getDate() - days));

  const bean = (overrides) => ({
    roastery: 'Sagara Roastery',
    origin: 'Aceh, Indonesia',
    roast: 'Medium',
    process: 'Natural',
    price: 100000,
    weightG: 100,
    doseG: 10,
    purchased: ago(15),
    roasted: ago(20),
    notes: 'Dark chocolate, ripe plum, brown sugar',
    image: 'assets/img/gayo.jpg',
    remainingG: 70,
    rating: 4.6,
    archived: false,
    ...overrides,
  });

  const beans = [
    bean({ id: 'gayo', name: 'Gayo Natural', rating: 4.8 }),
    bean({
      id: 'kintamani',
      name: 'Kintamani Washed',
      roastery: 'Halaman Roastery',
      origin: 'Bali, Indonesia',
      process: 'Washed',
      price: 150000,
      weightG: 250,
      doseG: 15,
      purchased: ago(24),
      roasted: ago(28),
      notes: 'Citrus, jasmine, clean finish',
      image: 'assets/img/kintamani.jpg',
      remainingG: 160,
    }),
    bean({
      id: 'aceh-wine',
      name: 'Aceh Gayo Wine',
      roast: 'Dark',
      price: 95000,
      remainingG: 0,
      archived: true,
      purchased: ago(120),
      roasted: ago(125),
    }),
  ];

  const brew = (id, b, method, when, overrides = {}) => ({
    id,
    kind: 'brew',
    title: b.name,
    beanId: b.id,
    method,
    doseG: b.doseG,
    waterMl: b.doseG * 16,
    tempC: 92,
    time: '2:30',
    grind: 'Medium-fine',
    ratio: '1:16',
    cafe: null,
    location: null,
    qty: null,
    price: Math.round((b.price / b.weightG) * b.doseG),
    rating: 4.5,
    notes: 'Balanced, sweet finish.',
    at: localIso(when),
    image: 'assets/img/brew-gayo.jpg',
    favorite: false,
    extras: [],
    ...overrides,
  });

  const cafe = (id, title, name, location, price, when, image, overrides = {}) => ({
    id,
    kind: 'cafe',
    title,
    beanId: null,
    method: null,
    doseG: null,
    waterMl: null,
    tempC: null,
    time: null,
    grind: null,
    ratio: null,
    cafe: name,
    location,
    qty: 1,
    price,
    rating: 4.5,
    notes: 'Bright espresso, silky milk, a clean caramel finish.',
    at: localIso(when),
    image,
    favorite: false,
    extras: [],
    ...overrides,
  });

  const [gayo, kintamani] = beans;
  const entries = [
    cafe('e3', 'Iced Latte', 'Kopi Tuku', 'Cikini, Jakarta', 25000, at(0, 12, 30), 'assets/img/iced-latte.jpg'),
    brew('e2', kintamani, 'V60', at(0, 10, 40), { notes: 'Clean, floral, bright citrus' }),
    brew('e1', gayo, 'Immersion', at(0, 8, 15), { notes: 'Dark cocoa, plum, silky body' }),
    cafe('e4', 'Americano', 'Anomali Coffee', 'Menteng, Jakarta', 28000, at(1, 16, 10), 'assets/img/americano.jpg', { favorite: true, rating: 4.0 }),
    brew('e5', kintamani, 'V60', at(1, 9, 15), { favorite: true }),
    brew('e6', gayo, 'AeroPress', at(2, 8, 30)),
    cafe('e7', 'Kopi Susu Gula Aren', 'Kopi Tuku', 'Cikini, Jakarta', 22000, at(3, 15, 30), 'assets/img/kopi-susu.jpg'),
    brew('e8', gayo, 'V60', at(5, 7, 45)),
  ];

  return {
    schemaVersion: 2,
    savedAt: new Date().toISOString(),
    beans,
    entries,
    settings: {
      name: 'Raka Pratama',
      email: 'raka@brewlog.id',
      doseG: 10,
      method: 'V60',
      budget: 1000000,
      theme: 'light',
      reminderAt: '08:00',
      reminderOn: true,
      lowStockOn: true,
    },
    favoritesOrder: ['gayo', 'kintamani'],
    tombstones: [],
  };
}
