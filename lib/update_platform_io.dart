import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

bool get supportsInAppInstall => Platform.isAndroid;

const _channel = MethodChannel('brewlog/updater');

class _DigestSink implements Sink<crypto.Digest> {
  crypto.Digest? value;

  @override
  void add(crypto.Digest data) {
    value = data;
  }

  @override
  void close() {}
}

/// Streams the APK to a private temp file, hashing as it goes. The file is only
/// renamed into place when the SHA-256 matches the digest published by the
/// release, so a truncated or swapped download never reaches the installer.
Future<String> downloadFile(
  String url, {
  required String sha256,
  required int maxBytes,
  required void Function(int received, int? total) onProgress,
}) async {
  if (sha256.isEmpty) throw Exception('Rilis tidak menyertakan checksum SHA-256');
  final dir = await getTemporaryDirectory();
  final part = File('${dir.path}/brewlog-update.apk.part');
  final finalFile = File('${dir.path}/brewlog-update.apk');
  final client = http.Client();
  IOSink? sink;
  try {
    final res = await client.send(http.Request('GET', Uri.parse(url)));
    if (res.statusCode != 200) throw Exception('Unduh gagal (${res.statusCode})');
    final total = res.contentLength;
    if (total != null && total > maxBytes) throw Exception('Ukuran APK tidak wajar');
    final digestSink = _DigestSink();
    final hashSink = crypto.sha256.startChunkedConversion(digestSink);
    sink = part.openWrite();
    var received = 0;
    await for (final chunk in res.stream) {
      received += chunk.length;
      if (received > maxBytes) throw Exception('Ukuran APK melebihi batas');
      hashSink.add(chunk);
      sink.add(chunk);
      onProgress(received, total);
    }
    hashSink.close();
    await sink.flush();
    await sink.close();
    sink = null;
    final actual = (digestSink.value ?? crypto.sha256.convert(const [])).toString();
    if (actual != sha256.toLowerCase()) {
      throw Exception('Checksum APK tidak cocok, unduhan dibatalkan');
    }
    if (await finalFile.exists()) await finalFile.delete();
    await part.rename(finalFile.path);
    return finalFile.path;
  } catch (_) {
    try {
      await sink?.close();
    } catch (_) {}
    try {
      if (await part.exists()) await part.delete();
    } catch (_) {}
    rethrow;
  } finally {
    client.close();
  }
}

/// Hands the APK path to the Android installer via the host activity. Returns
/// false when the user still has to grant "install unknown apps" first.
Future<bool> installApk(String path) async {
  if (!Platform.isAndroid) return false;
  final ok = await _channel.invokeMethod<bool>('install', {'path': path});
  return ok ?? false;
}
