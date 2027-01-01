import 'dart:math';

class Bean {
  String id;
  String name;
  String roastery;
  String origin;
  String roast;
  String process;
  double price;
  int weightG;
  int doseG;
  String purchased;
  String roasted;
  String notes;
  String image;
  double remainingG;
  double? rating;
  bool archived;

  Bean({
    required this.id,
    required this.name,
    required this.roastery,
    required this.origin,
    required this.roast,
    required this.process,
    required this.price,
    required this.weightG,
    required this.doseG,
    required this.purchased,
    required this.roasted,
    required this.notes,
    required this.image,
    required this.remainingG,
    this.rating,
    this.archived = false,
  });

  double get costPerGram => weightG > 0 ? price / weightG : 0;
  double get costPerCup => costPerGram * doseG;
  int get cupsLeft => doseG > 0 ? (remainingG / doseG).floor() : 0;
  double get remainingPct => weightG > 0 ? (remainingG / weightG).clamp(0, 1).toDouble() : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'roastery': roastery,
        'origin': origin,
        'roast': roast,
        'process': process,
        'price': price,
        'weightG': weightG,
        'doseG': doseG,
        'purchased': purchased,
        'roasted': roasted,
        'notes': notes,
        'image': image,
        'remainingG': remainingG,
        'rating': rating,
        'archived': archived,
      };

  static Bean fromJson(Map<String, dynamic> j) => Bean(
        id: j['id'] as String,
        name: j['name'] as String,
        roastery: j['roastery'] as String,
        origin: j['origin'] as String,
        roast: j['roast'] as String,
        process: j['process'] as String,
        price: (j['price'] as num).toDouble(),
        weightG: (j['weightG'] as num).toInt(),
        doseG: (j['doseG'] as num).toInt(),
        purchased: j['purchased'] as String,
        roasted: j['roasted'] as String,
        notes: j['notes'] as String,
        image: j['image'] as String,
        remainingG: (j['remainingG'] as num).toDouble(),
        rating: (j['rating'] as num?)?.toDouble(),
        archived: j['archived'] as bool? ?? false,
      );
}

class Entry {
  String id;
  String kind; // 'brew' | 'cafe'
  String title;
  String? beanId;
  String? method;
  int? doseG;
  int? waterMl;
  int? tempC;
  String? time;
  String? grind;
  String? ratio;
  String? cafe;
  String? location;
  int? qty;
  double price;
  double rating;
  String? notes;
  DateTime at;
  String image;
  bool favorite;
  List<String> extras;

  /// Optional gallery, added at log time or later. Each item is either a
  /// compressed inline data URI or an existing asset/http path.
  List<String> photos;

  Entry({
    required this.id,
    required this.kind,
    required this.title,
    this.beanId,
    this.method,
    this.doseG,
    this.waterMl,
    this.tempC,
    this.time,
    this.grind,
    this.ratio,
    this.cafe,
    this.location,
    this.qty,
    required this.price,
    required this.rating,
    this.notes,
    required this.at,
    required this.image,
    this.favorite = false,
    this.extras = const [],
    this.photos = const [],
  });

  int get cups => kind == 'brew' ? 1 : (qty ?? 1);

  /// First gallery photo when present, otherwise the entry's built-in image.
  String get cover => photos.isNotEmpty ? photos.first : image;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'title': title,
        'beanId': beanId,
        'method': method,
        'doseG': doseG,
        'waterMl': waterMl,
        'tempC': tempC,
        'time': time,
        'grind': grind,
        'ratio': ratio,
        'cafe': cafe,
        'location': location,
        'qty': qty,
        'price': price,
        'rating': rating,
        'notes': notes,
        'at': at.toIso8601String(),
        'image': image,
        'favorite': favorite,
        'extras': extras,
        'photos': photos,
      };

  static Entry fromJson(Map<String, dynamic> j) => Entry(
        id: j['id'] as String,
        kind: j['kind'] as String,
        title: j['title'] as String,
        beanId: j['beanId'] as String?,
        method: j['method'] as String?,
        doseG: (j['doseG'] as num?)?.toInt(),
        waterMl: (j['waterMl'] as num?)?.toInt(),
        tempC: (j['tempC'] as num?)?.toInt(),
        time: j['time'] as String?,
        grind: j['grind'] as String?,
        ratio: j['ratio'] as String?,
        cafe: j['cafe'] as String?,
        location: j['location'] as String?,
        qty: (j['qty'] as num?)?.toInt(),
        price: (j['price'] as num).toDouble(),
        rating: (j['rating'] as num).toDouble(),
        notes: j['notes'] as String?,
        at: DateTime.parse(j['at'] as String),
        image: j['image'] as String,
        favorite: j['favorite'] as bool? ?? false,
        extras: ((j['extras'] as List?) ?? const []).map((e) => e.toString()).toList(),
        photos: ((j['photos'] as List?) ?? const []).map((e) => e.toString()).toList(),
      );
}

class AppSettings {
  String name;
  String email;
  int doseG;
  String method;
  double budget;
  String theme; // light | dark | auto
  String reminderAt;
  bool reminderOn;
  bool lowStockOn;

  AppSettings({
    this.name = 'Raka Pratama',
    this.email = 'raka@brewlog.id',
    this.doseG = 10,
    this.method = 'V60',
    this.budget = 1000000,
    this.theme = 'light',
    this.reminderAt = '08:00',
    this.reminderOn = true,
    this.lowStockOn = true,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'doseG': doseG,
        'method': method,
        'budget': budget,
        'theme': theme,
        'reminderAt': reminderAt,
        'reminderOn': reminderOn,
        'lowStockOn': lowStockOn,
      };

  static AppSettings fromJson(Map<String, dynamic> j) => AppSettings(
        name: j['name'] as String? ?? 'Raka Pratama',
        email: j['email'] as String? ?? 'raka@brewlog.id',
        doseG: (j['doseG'] as num?)?.toInt() ?? 10,
        method: j['method'] as String? ?? 'V60',
        budget: (j['budget'] as num?)?.toDouble() ?? 1000000,
        theme: j['theme'] as String? ?? 'light',
        reminderAt: j['reminderAt'] as String? ?? '08:00',
        reminderOn: j['reminderOn'] as bool? ?? true,
        lowStockOn: j['lowStockOn'] as bool? ?? true,
      );
}

const kMethods = ['V60', 'Immersion', 'AeroPress', 'French Press', 'Espresso', 'Cold Brew', 'Clever Dripper', 'Custom'];
const kRoasts = ['Light', 'Medium', 'Medium-dark', 'Dark'];
const kProcesses = ['Natural', 'Washed', 'Honey', 'Anaerobic', 'Wet-hulled'];
const kExtras = [
  ('No extras', 0),
  ('Oat milk', 4000),
  ('Filter', 500),
  ('Syrup', 2000),
  ('Sugar', 0),
  ('Other', 0),
];

String _isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SeedData {
  final List<Bean> beans;
  final List<Entry> entries;
  final List<String> favoritesOrder;
  SeedData(this.beans, this.entries, this.favoritesOrder);
}

SeedData buildSeed([DateTime? nowIn]) {
  final now = nowIn ?? DateTime.now();
  final day = const Duration(days: 1);
  DateTime at(int daysAgo, int h, [int m = 0]) {
    final d = now.subtract(day * daysAgo);
    return DateTime(d.year, d.month, d.day, h, m);
  }

  String ago(int days) => _isoDate(now.subtract(day * days));

  final beans = <Bean>[
    Bean(id: 'gayo', name: 'Gayo Natural', roastery: 'Sagara Roastery', origin: 'Aceh, Indonesia', roast: 'Medium', process: 'Natural', price: 100000, weightG: 100, doseG: 10, purchased: ago(15), roasted: ago(20), notes: 'Dark chocolate, ripe plum, brown sugar', image: 'assets/img/gayo.jpg', remainingG: 70, rating: 4.8),
    Bean(id: 'kintamani', name: 'Kintamani Washed', roastery: 'Halaman Roastery', origin: 'Bali, Indonesia', roast: 'Medium', process: 'Washed', price: 150000, weightG: 250, doseG: 15, purchased: ago(24), roasted: ago(28), notes: 'Citrus, jasmine, clean finish', image: 'assets/img/kintamani.jpg', remainingG: 160, rating: 4.6),
    Bean(id: 'kerinci', name: 'Kerinci Honey', roastery: 'Sagara Roastery', origin: 'Jambi, Indonesia', roast: 'Light', process: 'Honey', price: 105000, weightG: 100, doseG: 10, purchased: ago(9), roasted: ago(12), notes: 'Brown sugar, cinnamon, ripe pear', image: 'assets/img/kerinci.jpg', remainingG: 90, rating: 4.5),
    Bean(id: 'flores', name: 'Flores Bajawa', roastery: 'Sagara Roastery', origin: 'Flores, Indonesia', roast: 'Medium-dark', process: 'Wet-hulled', price: 104000, weightG: 100, doseG: 10, purchased: ago(34), roasted: ago(38), notes: 'Cocoa nib, cedar, brown spice', image: 'assets/img/flores.jpg', remainingG: 62, rating: 4.4),
    Bean(id: 'toraja', name: 'Toraja Sapan', roastery: 'Halaman Roastery', origin: 'Sulawesi, Indonesia', roast: 'Medium', process: 'Natural', price: 120000, weightG: 200, doseG: 15, purchased: ago(46), roasted: ago(50), notes: 'Dark cherry, clove, syrupy body', image: 'assets/img/kintamani.jpg', remainingG: 55, rating: 4.3),
    Bean(id: 'aceh-wine', name: 'Aceh Gayo Wine', roastery: 'Sagara Roastery', origin: 'Aceh, Indonesia', roast: 'Dark', process: 'Natural', price: 95000, weightG: 100, doseG: 10, purchased: ago(120), roasted: ago(125), notes: 'Wine, dark berries, tobacco', image: 'assets/img/gayo.jpg', remainingG: 0, rating: 4.2, archived: true),
  ];

  final entries = <Entry>[];
  var seq = 0;

  Entry brew(Bean b, String method, DateTime when, {double rating = 4.5, String notes = 'Balanced, sweet finish.'}) => Entry(
        id: 'e${++seq}',
        kind: 'brew',
        title: b.name,
        beanId: b.id,
        method: method,
        doseG: b.doseG,
        waterMl: b.doseG * 16,
        tempC: 92,
        time: '2:30',
        grind: 'Medium-fine',
        ratio: '1:16',
        price: (b.costPerCup).roundToDouble(),
        rating: rating,
        notes: notes,
        at: when,
        image: 'assets/img/brew-gayo.jpg',
      );

  Entry cafe(String title, String cafe, String loc, double price, DateTime when, String img, {double rating = 4.5, String notes = 'Bright espresso, silky milk, a clean caramel finish.'}) => Entry(
        id: 'e${++seq}',
        kind: 'cafe',
        title: title,
        cafe: cafe,
        location: loc,
        qty: 1,
        price: price,
        rating: rating,
        notes: notes,
        at: when,
        image: img,
      );

  final gayo = beans[0], kint = beans[1];

  // today (design copy)
  entries.add(brew(gayo, 'Immersion', at(0, 8, 15), notes: 'Dark cocoa, plum, silky body'));
  entries.add(brew(kint, 'V60', at(0, 10, 40), notes: 'Clean, floral, bright citrus'));
  entries.add(cafe('Kopi Susu Gula Aren', 'Kopi Tuku', 'Cikini, Jakarta', 22000, at(0, 15, 30), 'assets/img/kopi-susu.jpg', notes: 'Sweet, creamy, a little smoky'));
  entries.add(cafe('Iced Latte', 'Kopi Tuku', 'Cikini, Jakarta', 25000, at(0, 12, 30), 'assets/img/iced-latte.jpg'));

  // yesterday
  entries.add(brew(gayo, 'Immersion', at(1, 6, 42)));
  entries.add(brew(kint, 'V60', at(1, 9, 15)));
  entries.add(cafe('Iced Latte', 'Kopi Tuku', 'Cikini, Jakarta', 25000, at(1, 12, 30), 'assets/img/iced-latte.jpg'));
  entries.add(cafe('Americano', 'Anomali Coffee', 'Menteng, Jakarta', 28000, at(1, 16, 10), 'assets/img/americano.jpg', rating: 4.0));

  // history
  final rnd = Random(20270617);
  final active = beans.where((b) => !b.archived).toList();
  const cafes = [('Kopi Tuku', 'Cikini, Jakarta'), ('Anomali Coffee', 'Menteng, Jakarta'), ('Titik Temu', 'Tebet, Jakarta'), ('Sayhello', 'Kemang, Jakarta')];
  const drinks = [('Iced Latte', 25000.0, 'assets/img/iced-latte.jpg'), ('Kopi Susu Gula Aren', 22000.0, 'assets/img/kopi-susu.jpg'), ('Americano', 28000.0, 'assets/img/americano.jpg'), ('Cappuccino', 30000.0, 'assets/img/cafe.jpg')];

  for (var off = 2; off <= 120; off++) {
    final r = rnd.nextDouble();
    final count = off <= 7
        ? 1 + rnd.nextInt(2)
        : r < 0.12
            ? 0
            : r < 0.42
                ? 1
                : r < 0.74
                    ? 2
                    : r < 0.92
                        ? 3
                        : 4;
    for (var i = 0; i < count; i++) {
      final isCafe = rnd.nextDouble() < 0.36;
      final hour = 6 + rnd.nextInt(12);
      final minute = rnd.nextInt(60);
      if (isCafe) {
        final c = cafes[rnd.nextInt(cafes.length)];
        final d = drinks[rnd.nextInt(drinks.length)];
        entries.add(cafe(d.$1, c.$1, c.$2, d.$2, at(off, hour, minute), d.$3, rating: rnd.nextDouble() < 0.5 ? 4.5 : 4.0));
      } else {
        final b = active[rnd.nextInt(active.length)];
        final method = kMethods[rnd.nextInt(6)];
        entries.add(brew(b, method, at(off, hour, minute), rating: rnd.nextDouble() < 0.55 ? 4.5 : 4.0));
      }
    }
  }

  entries.sort((a, b) => b.at.compareTo(a.at));
  return SeedData(beans, entries, ['gayo', 'kintamani', 'kerinci', 'flores']);
}
