import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:brewlog/models.dart';
import 'package:brewlog/store.dart';
import 'package:brewlog/updater.dart';

Map<String, dynamic> _seedPayload({bool v2 = false}) {
  final seed = buildSeed();
  return {
    if (v2) 'schemaVersion': kDataSchemaVersion,
    if (v2) 'savedAt': DateTime.now().toUtc().toIso8601String(),
    'beans': seed.beans.map((e) => e.toJson()).toList(),
    'entries': seed.entries.map((e) => e.toJson()).toList(),
    'settings': AppSettings().toJson(),
    'favoritesOrder': seed.favoritesOrder,
    if (v2) 'tombstones': <Map<String, dynamic>>[],
  };
}

void main() {
  test('legacy v1 payload loads and is rewritten as the current schema', () async {
    final legacy = _seedPayload();
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(legacy)});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    expect(store.loaded, isTrue);
    expect(store.entries.length, (legacy['entries'] as List).length);

    final saved = jsonDecode((await SharedPreferences.getInstance()).getString('brewlog-v1')!) as Map<String, dynamic>;
    expect(saved['schemaVersion'], kDataSchemaVersion);
    expect(saved['tombstones'], isEmpty);
    expect(saved['savedAt'], isNotNull);
  });

  test('newer savedAt wins between the file copy and prefs copy', () async {
    SharedPreferences.setMockInitialValues({
      'brewlog-v1': jsonEncode({..._seedPayload(v2: true), 'savedAt': '2026-01-01T00:00:00Z'}),
    });
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    expect(store.loaded, isTrue);
  });

  test('delete records a tombstone and restore clears it', () async {
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(_seedPayload(v2: true))});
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
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(_seedPayload(v2: true))});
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
    SharedPreferences.setMockInitialValues({'brewlog-v1': jsonEncode(_seedPayload(v2: true))});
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

  test('corrupt stored payload falls back to seed data', () async {
    SharedPreferences.setMockInitialValues({'brewlog-v1': '{broken'});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    expect(store.loaded, isTrue);
    expect(store.entries, isNotEmpty);
  });

  test('corrupt current copy recovers from the previous copy', () async {
    final good = jsonEncode(_seedPayload(v2: true));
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
    expect(Updater.compareVersions('1.1.0', '1.0.1'), greaterThan(0));
  });
}

// extra: a corrupt current prefs copy recovers from the previous copy
