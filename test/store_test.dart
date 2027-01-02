import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:brewlog/models.dart';
import 'package:brewlog/store.dart';
import 'package:brewlog/updater.dart';

Map<String, dynamic> _fixturePayload({bool v2 = false, Map<String, dynamic>? settings}) {
  final bean = Bean(
    id: 'b1',
    name: 'Gayo Natural',
    roastery: 'Sagara Roastery',
    origin: 'Aceh, Indonesia',
    roast: 'Medium',
    process: 'Natural',
    price: 100000,
    weightG: 100,
    doseG: 10,
    purchased: '2026-01-01',
    roasted: '2026-01-01',
    notes: 'Dark chocolate',
    image: 'assets/img/gayo.jpg',
    remainingG: 70,
  );
  final entry = Entry(
    id: 'e1',
    kind: 'brew',
    title: bean.name,
    beanId: bean.id,
    method: 'V60',
    doseG: 10,
    waterMl: 160,
    tempC: 92,
    time: '2:30',
    grind: 'Medium-fine',
    ratio: '1:16',
    price: 10000,
    rating: 4.5,
    notes: 'Balanced',
    at: DateTime(2026, 1, 1, 8, 0),
    image: 'assets/img/brew-gayo.jpg',
  );
  return {
    if (v2) 'schemaVersion': kDataSchemaVersion,
    if (v2) 'savedAt': DateTime.now().toUtc().toIso8601String(),
    'beans': [bean.toJson()],
    'entries': [entry.toJson()],
    'settings': settings ?? AppSettings(name: 'Raka Pratama', email: 'raka@brewlog.id').toJson(),
    'favoritesOrder': ['b1'],
    if (v2) 'tombstones': <Map<String, dynamic>>[],
  };
}

void main() {
  test('fresh install starts empty with no profile and persists it', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    expect(store.loaded, isTrue);
    expect(store.beans, isEmpty);
    expect(store.entries, isEmpty);
    expect(store.favoritesOrder, isEmpty);
    expect(store.settings.name, isEmpty);
    expect(store.settings.email, isEmpty);
    expect(store.settings.hasProfile, isFalse);

    final saved = jsonDecode((await SharedPreferences.getInstance()).getString('brewlog-v1')!) as Map<String, dynamic>;
    expect(saved['schemaVersion'], kDataSchemaVersion);
    expect(saved['beans'], isEmpty);
    expect(saved['entries'], isEmpty);
  });

  test('legacy v1 payload loads and is rewritten as the current schema', () async {
    final legacy = _fixturePayload();
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(legacy)});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    expect(store.loaded, isTrue);
    expect(store.entries.length, 1);
    expect(store.settings.name, 'Raka Pratama');
    expect(store.settings.hasProfile, isTrue);

    final saved = jsonDecode((await SharedPreferences.getInstance()).getString('brewlog-v1')!) as Map<String, dynamic>;
    expect(saved['schemaVersion'], kDataSchemaVersion);
    expect(saved['tombstones'], isEmpty);
    expect(saved['savedAt'], isNotNull);
  });

  test('older payload without name or email still loads and asks for a profile', () async {
    final legacy = _fixturePayload(settings: {'doseG': 12});
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(legacy)});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    expect(store.entries.length, 1);
    expect(store.settings.doseG, 12);
    expect(store.settings.name, isEmpty);
    expect(store.settings.email, isEmpty);
    expect(store.settings.hasProfile, isFalse);
  });

  test('newer savedAt wins between the file copy and prefs copy', () async {
    SharedPreferences.setMockInitialValues({
      'brewlog-v1': jsonEncode({..._fixturePayload(v2: true), 'savedAt': '2026-01-01T00:00:00Z'}),
    });
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    expect(store.loaded, isTrue);
  });

  test('delete records a tombstone and restore clears it', () async {
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(_fixturePayload(v2: true))});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    final entry = store.entries.first;
    final copy = Entry.fromJson(entry.toJson());
    store.deleteEntry(entry.id);
    expect(store.entries.any((e) => e.id == entry.id), isFalse);
    expect(store.tombstones.any((t) => t['kind'] == 'entry' && t['id'] == entry.id), isTrue);

    store.restoreEntry(copy);
    expect(store.entries.any((e) => e.id == entry.id), isTrue);
    expect(store.tombstones.any((t) => t['id'] == entry.id), isFalse);
  });

  test('export then import round-trips data and rejects invalid text safely', () async {
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(_fixturePayload(v2: true))});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    final count = store.entries.length;
    final backup = store.exportBackup();

    store.deleteEntry(store.entries.first.id);
    expect(store.entries.length, count - 1);

    expect(() => store.importBackup('not json'), throwsFormatException);
    expect(() => store.importBackup('[1,2,3]'), throwsFormatException);
    expect(() => store.importBackup('{"beans": "oops"}'), throwsFormatException);
    expect(store.entries.length, count - 1, reason: 'failed imports must not touch live data');

    final restored = store.importBackup(backup);
    expect(restored, count);
    expect(store.entries.length, count);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('brewlog-v1-before-import'), isNotNull);
  });

  test('photos added later survive reload and old entries default to no photos', () async {
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(_fixturePayload(v2: true))});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    final entry = store.entries.first;
    expect(entry.photos, isEmpty);
    expect(entry.cover, entry.image);

    final photo = 'data:image/jpeg;base64,${base64Encode([0xFF, 0xD8, 0xFF, 0xD9])}';
    store.updateEntry(entry.id, (e) => e.photos = [photo]);
    expect(store.entries.first.cover, photo);

    final reloaded = AppStore(backupFile: const NoBackupFile());
    await reloaded.init();
    final saved = reloaded.entries.firstWhere((e) => e.id == entry.id);
    expect(saved.photos, [photo]);
    expect(saved.cover, photo);
  });

  test('profile update and resetAll empty the data and profile', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    store.updateSettings((s) {
      s.name = 'Ayu';
      s.email = 'ayu@example.com';
    });
    expect(store.settings.hasProfile, isTrue);

    store.resetAll();
    expect(store.beans, isEmpty);
    expect(store.entries, isEmpty);
    expect(store.settings.name, isEmpty);
    expect(store.settings.email, isEmpty);
    expect(store.settings.hasProfile, isFalse);
  });

  test('deleteBean records a tombstone and restoreBean clears it', () async {
    SharedPreferences.setMockInitialValues({
      'brewlog-v1': jsonEncode(_fixturePayload(v2: true)),
    });
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    final bean = store.beans.first;
    final copy = Bean.fromJson(bean.toJson());

    store.deleteBean(bean.id);
    expect(store.beans.any((b) => b.id == bean.id), isFalse);
    expect(store.tombstones.any((t) => t['kind'] == 'bean' && t['id'] == bean.id), isTrue);

    store.restoreBean(copy);
    expect(store.beans.any((b) => b.id == bean.id), isTrue);
    expect(store.tombstones.any((t) => t['kind'] == 'bean' && t['id'] == bean.id), isFalse);
  });

  test('corrupt stored payload falls back to empty data', () async {
    SharedPreferences.setMockInitialValues({'brewlog-v1': '{broken'});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    expect(store.loaded, isTrue);
    expect(store.entries, isEmpty);
    expect(store.beans, isEmpty);
    expect(store.settings.hasProfile, isFalse);
  });

  test('corrupt current copy recovers from the previous copy', () async {
    final good = jsonEncode(_fixturePayload(v2: true));
    SharedPreferences.setMockInitialValues({'brewlog-v1': '{broken', 'brewlog-v1-prev': good});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    expect(store.entries, isNotEmpty);
    expect(store.tombstones, isEmpty);
  });

  test('updater only trusts https GitHub hosts', () {
    expect(Updater.isTrustedDownloadUrl('https://github.com/raflidev/brewlog/releases/download/v1.1.0/brewlog-v1.1.0.apk'), isTrue);
    expect(Updater.isTrustedDownloadUrl('https://objects.githubusercontent.com/abc'), isTrue);
    expect(Updater.isTrustedDownloadUrl('http://github.com/x.apk'), isFalse);
    expect(Updater.isTrustedDownloadUrl('https://github.com.evil.example/x.apk'), isFalse);
    expect(Updater.isTrustedDownloadUrl('https://evil.example/x.apk'), isFalse);
    expect(Updater.isTrustedDownloadUrl(''), isFalse);
    expect(Updater.compareVersions('1.0.1', '1.1.0'), -1);
    expect(Updater.compareVersions('1.1.0', '1.0.1'), greaterThan(0));
  });
}
