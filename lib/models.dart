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
    this.name = '',
    this.email = '',
    this.doseG = 10,
    this.method = 'V60',
    this.budget = 1000000,
    this.theme = 'light',
    this.reminderAt = '08:00',
    this.reminderOn = true,
    this.lowStockOn = true,
  });

  bool get hasProfile => name.trim().isNotEmpty && email.trim().isNotEmpty;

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
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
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

