import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'persistence_stub.dart' if (dart.library.io) 'persistence_io.dart' as storage;

/// Current on-disk payload shape. Bump it whenever the JSON gains a field a
/// reader must understand; older payloads (no schemaVersion) are schema v1.
/// v3 adds the optional `photos` gallery to entries.
const kDataSchemaVersion = 3;

/// Prefs key kept from the first release. It stays the web store and the
/// mirror copy on phones, so the old payload remains readable forever.
const _kDataKey = 'brewlog-v1';
const _kPrevKey = 'brewlog-v1-prev';
const _kBeforeImportKey = 'brewlog-v1-before-import';

/// Where the durable copy of the payload lives. Phones use an app-private file
/// with an atomic write; web (and tests) keep the shared_preferences copy only.
abstract class BackupFile {
  const BackupFile();
  Future<String?> read();
  Future<void> write(String payload);
}

class PlatformBackupFile extends BackupFile {
  const PlatformBackupFile();
  @override
  Future<String?> read() => storage.readBackupFile();
  @override
  Future<void> write(String payload) => storage.writeBackupFile(payload);
}

class NoBackupFile extends BackupFile {
  const NoBackupFile();
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String payload) async {}
}

class AppStore extends ChangeNotifier {
  AppStore({BackupFile backupFile = const PlatformBackupFile()}) : _file = backupFile;

  final BackupFile _file;
  List<Bean> beans = [];
  List<Entry> entries = [];
  AppSettings settings = AppSettings();
  List<String> favoritesOrder = [];

  /// Soft deletes kept so a future API sync can replay deletions instead of
  /// resurrecting rows. Shape: {kind: 'entry'|'bean', id, deletedAt}.
  List<Map<String, dynamic>> tombstones = [];
  bool loaded = false;
  String? persistError;
  SharedPreferences? _prefs;

  Map<String, dynamic> toPayload() => {
        'schemaVersion': kDataSchemaVersion,
        'savedAt': DateTime.now().toUtc().toIso8601String(),
        'beans': beans.map((e) => e.toJson()).toList(),
        'entries': entries.map((e) => e.toJson()).toList(),
        'settings': settings.toJson(),
        'favoritesOrder': favoritesOrder,
        'tombstones': tombstones,
      };

  /// Parses a payload into fresh values and only then assigns them, so a bad
  /// backup or corrupt file leaves the live data untouched.
  bool _applyPayload(Map<String, dynamic> j) {
    try {
      final newBeans = (j['beans'] as List).map((e) => Bean.fromJson(e as Map<String, dynamic>)).toList();
      final newEntries = (j['entries'] as List).map((e) => Entry.fromJson(e as Map<String, dynamic>)).toList();
      final newSettings = j['settings'] is Map<String, dynamic> ? AppSettings.fromJson(j['settings'] as Map<String, dynamic>) : AppSettings();
      final newFavorites = (j['favoritesOrder'] as List? ?? const []).map((e) => e.toString()).toList();
      final newTombstones = (j['tombstones'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      beans = newBeans;
      entries = newEntries;
      settings = newSettings;
      favoritesOrder = newFavorites;
      tombstones = newTombstones;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final parsed = <(int, Map<String, dynamic>)>[];
    for (final raw in [await _file.read(), _prefs!.getString(_kDataKey), _prefs!.getString(_kPrevKey)]) {
      if (raw == null) continue;
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        final at = DateTime.tryParse('${j['savedAt'] ?? ''}')?.millisecondsSinceEpoch ?? 0;
        parsed.add((at, j));
      } catch (_) {}
    }
    parsed.sort((a, b) => b.$1.compareTo(a.$1));
    var applied = false;
    for (final (_, j) in parsed) {
      if (_applyPayload(j)) {
        applied = true;
        break;
      }
    }
    if (!applied) {
      // A fresh install starts empty; name and email are asked on onboarding.
      beans = [];
      entries = [];
      favoritesOrder = [];
      settings = AppSettings();
      tombstones = [];
    }
    loaded = true;
    notifyListeners();
    await persist();
  }

  Future<void> persist() async {
    final payload = jsonEncode(toPayload());
    try {
      final p = _prefs;
      if (p != null) {
        final current = p.getString(_kDataKey);
        if (current != null && current != payload) await p.setString(_kPrevKey, current);
        await p.setString(_kDataKey, payload);
      }
      await _file.write(payload);
      persistError = null;
    } catch (e) {
      persistError = e.toString();
    }
  }

  void _tombstone(String kind, String id) {
    tombstones.removeWhere((t) => t['kind'] == kind && t['id'] == id);
    tombstones.add({'kind': kind, 'id': id, 'deletedAt': DateTime.now().toUtc().toIso8601String()});
  }

  void _untombstone(String kind, String id) {
    tombstones.removeWhere((t) => t['kind'] == kind && t['id'] == id);
  }

  String addEntry(Entry e) {
    e.id = e.id.isEmpty ? 'e${DateTime.now().microsecondsSinceEpoch}' : e.id;
    entries.insert(0, e);
    _untombstone('entry', e.id);
    if (e.kind == 'brew' && e.beanId != null) {
      final idx = beans.indexWhere((b) => b.id == e.beanId);
      if (idx >= 0) {
        beans[idx].remainingG = (beans[idx].remainingG - (e.doseG ?? 0)).clamp(0, 1e9).toDouble();
      }
    }
    notifyListeners();
    persist();
    return e.id;
  }

  void restoreEntry(Entry e) {
    entries.insert(0, e);
    _untombstone('entry', e.id);
    notifyListeners();
    persist();
  }

  void deleteEntry(String id) {
    entries.removeWhere((e) => e.id == id);
    _tombstone('entry', id);
    notifyListeners();
    persist();
  }

  void toggleFavorite(String id) {
    final idx = entries.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      entries[idx].favorite = !entries[idx].favorite;
      notifyListeners();
      persist();
    }
  }

  void updateEntry(String id, void Function(Entry e) change) {
    final idx = entries.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      change(entries[idx]);
      notifyListeners();
      persist();
    }
  }

  Bean addBean(Bean b) {
    b.id = b.id.isEmpty ? 'b${DateTime.now().microsecondsSinceEpoch}' : b.id;
    beans.insert(0, b);
    _untombstone('bean', b.id);
    notifyListeners();
    persist();
    return b;
  }

  void deleteBean(String id) {
    beans.removeWhere((b) => b.id == id);
    _tombstone('bean', id);
    notifyListeners();
    persist();
  }

  void restoreBean(Bean b) {
    if (beans.any((x) => x.id == b.id)) return;
    beans.insert(0, b);
    _untombstone('bean', b.id);
    notifyListeners();
    persist();
  }

  void updateBean(String id, void Function(Bean b) change) {
    final idx = beans.indexWhere((b) => b.id == id);
    if (idx >= 0) {
      change(beans[idx]);
      notifyListeners();
      persist();
    }
  }

  void reorderFavorites(List<String> ids) {
    favoritesOrder = ids;
    notifyListeners();
    persist();
  }

  void updateSettings(void Function(AppSettings s) change) {
    change(settings);
    notifyListeners();
    persist();
  }

  void resetAll() {
    beans = [];
    entries = [];
    favoritesOrder = [];
    settings = AppSettings();
    tombstones = [];
    notifyListeners();
    persist();
  }

  /// Human-readable JSON of everything, for copying out before a reinstall or
  /// moving to another device.
  String exportBackup() => const JsonEncoder.withIndent('  ').convert(toPayload());

  /// Replaces local data with a previously exported backup. Throws
  /// [FormatException] when the text is not a readable backup; the current data
  /// is kept in prefs under a rollback key first.
  int importBackup(String raw) {
    dynamic decoded;
    try {
      decoded = jsonDecode(raw.trim());
    } catch (_) {
      throw const FormatException('Teks bukan JSON yang valid');
    }
    if (decoded is! Map<String, dynamic>) throw const FormatException('Backup harus berupa objek JSON');
    final p = _prefs;
    final current = p?.getString(_kDataKey);
    if (p != null && current != null) p.setString(_kBeforeImportKey, current);
    if (!_applyPayload(decoded)) throw const FormatException('Isi backup tidak dikenali');
    notifyListeners();
    persist();
    return entries.length;
  }
}

class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child}) : super(notifier: store);

  static AppStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    return scope!.notifier!;
  }

  static AppStore read(BuildContext context) {
    final el = context.getElementForInheritedWidgetOfExactType<StoreScope>();
    return (el!.widget as StoreScope).notifier!;
  }
}
