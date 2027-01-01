import 'dart:io';

import 'package:path_provider/path_provider.dart';

const _fileName = 'brewlog-data.json';
const _prevName = 'brewlog-data.prev.json';

Future<Directory?> _dir() async {
  try {
    return await getApplicationDocumentsDirectory().timeout(const Duration(seconds: 3));
  } catch (_) {
    return null;
  }
}

/// Returns the newest readable copy of the data file, or the previous good
/// copy when the main file is missing or empty.
Future<String?> readBackupFile() async {
  final dir = await _dir();
  if (dir == null) return null;
  for (final name in const [_fileName, _prevName]) {
    try {
      final f = File('${dir.path}/$name');
      if (await f.exists()) {
        final raw = await f.readAsString();
        if (raw.trim().isNotEmpty) return raw;
      }
    } catch (_) {}
  }
  return null;
}

/// Keeps the last good copy, then replaces the data file through a flushed
/// temp file and an atomic rename so a crash mid-write cannot truncate data.
Future<void> writeBackupFile(String payload) async {
  final dir = await _dir();
  if (dir == null) return;
  final main = File('${dir.path}/$_fileName');
  final prev = File('${dir.path}/$_prevName');
  final tmp = File('${dir.path}/$_fileName.tmp');
  try {
    if (await main.exists()) {
      try {
        await main.copy(prev.path);
      } catch (_) {}
    }
    await tmp.writeAsString(payload, flush: true);
    await tmp.rename(main.path);
  } catch (_) {
    try {
      if (await tmp.exists()) await tmp.delete();
    } catch (_) {}
  }
}
