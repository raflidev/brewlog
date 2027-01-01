import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class AppStore extends ChangeNotifier {
  List<Bean> beans = [];
  List<Entry> entries = [];
  AppSettings settings = AppSettings();
  List<String> favoritesOrder = [];
  bool loaded = false;
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString('brewlog-v1');
    var ok = false;
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        beans = (j['beans'] as List).map((e) => Bean.fromJson(e as Map<String, dynamic>)).toList();
        entries = (j['entries'] as List).map((e) => Entry.fromJson(e as Map<String, dynamic>)).toList();
        settings = AppSettings.fromJson(j['settings'] as Map<String, dynamic>);
        favoritesOrder = (j['favoritesOrder'] as List).map((e) => e.toString()).toList();
        ok = true;
      } catch (_) {
        ok = false;
      }
    }
    if (!ok) {
      final seed = buildSeed();
      beans = seed.beans;
      entries = seed.entries;
      favoritesOrder = seed.favoritesOrder;
      settings = AppSettings();
    }
    loaded = true;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final p = _prefs;
    if (p == null) return;
    await p.setString(
      'brewlog-v1',
      jsonEncode({
        'beans': beans.map((e) => e.toJson()).toList(),
        'entries': entries.map((e) => e.toJson()).toList(),
        'settings': settings.toJson(),
        'favoritesOrder': favoritesOrder,
      }),
    );
  }

  String addEntry(Entry e) {
    e.id = e.id.isEmpty ? 'e${DateTime.now().microsecondsSinceEpoch}' : e.id;
    entries.insert(0, e);
    if (e.kind == 'brew' && e.beanId != null) {
      final idx = beans.indexWhere((b) => b.id == e.beanId);
      if (idx >= 0) {
        beans[idx].remainingG = (beans[idx].remainingG - (e.doseG ?? 0)).clamp(0, 1e9).toDouble();
      }
    }
    notifyListeners();
    _persist();
    return e.id;
  }

  void restoreEntry(Entry e) {
    entries.insert(0, e);
    notifyListeners();
    _persist();
  }

  void deleteEntry(String id) {
    entries.removeWhere((e) => e.id == id);
    notifyListeners();
    _persist();
  }

  void toggleFavorite(String id) {
    final idx = entries.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      entries[idx].favorite = !entries[idx].favorite;
      notifyListeners();
      _persist();
    }
  }

  Bean addBean(Bean b) {
    b.id = b.id.isEmpty ? 'b${DateTime.now().microsecondsSinceEpoch}' : b.id;
    beans.insert(0, b);
    notifyListeners();
    _persist();
    return b;
  }

  void updateBean(String id, void Function(Bean b) change) {
    final idx = beans.indexWhere((b) => b.id == id);
    if (idx >= 0) {
      change(beans[idx]);
      notifyListeners();
      _persist();
    }
  }

  void reorderFavorites(List<String> ids) {
    favoritesOrder = ids;
    notifyListeners();
    _persist();
  }

  void updateSettings(void Function(AppSettings s) change) {
    change(settings);
    notifyListeners();
    _persist();
  }

  void resetAll() {
    final seed = buildSeed();
    beans = seed.beans;
    entries = seed.entries;
    favoritesOrder = seed.favoritesOrder;
    settings = AppSettings();
    notifyListeners();
    _persist();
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
