import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'update_platform_stub.dart' if (dart.library.io) 'update_platform_io.dart' as platform;

class ReleaseInfo {
  final String version;
  final String apkUrl;
  final String pageUrl;
  final String sha256Hex;
  const ReleaseInfo({required this.version, required this.apkUrl, required this.pageUrl, required this.sha256Hex});
}

class Updater {
  static const repo = 'raflidev/brewlog';
  static const releasesPage = 'https://github.com/$repo/releases/latest';
  static const maxApkBytes = 160 * 1024 * 1024;

  /// Only GitHub's own hosts serve release assets. Anything else is refused
  /// before a byte is downloaded.
  static const _trustedHosts = {'github.com', 'objects.githubusercontent.com', 'release-assets.githubusercontent.com'};

  static bool isTrustedDownloadUrl(String url) {
    final u = Uri.tryParse(url);
    return u != null && u.scheme == 'https' && _trustedHosts.contains(u.host);
  }

  static Future<PackageInfo> appInfo() => PackageInfo.fromPlatform();

  /// Returns >0 when [a] is newer than [b].
  static int compareVersions(String a, String b) {
    final pa = a.split('.').map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0).toList();
    final pb = b.split('.').map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0).toList();
    for (var i = 0; i < 4; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  static Future<ReleaseInfo> latest() async {
    http.Response res;
    try {
      res = await http.get(
        Uri.parse('https://api.github.com/repos/$repo/releases/latest'),
        headers: {'Accept': 'application/vnd.github+json', 'User-Agent': 'brewlog-app'},
      ).timeout(const Duration(seconds: 20));
    } catch (_) {
      throw Exception('Tidak bisa memeriksa pembaruan, periksa internet');
    }
    if (res.statusCode != 200) throw Exception('Gagal memeriksa pembaruan (${res.statusCode})');
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    final version = (j['tag_name'] as String? ?? '').replaceFirst(RegExp(r'^v'), '');
    final assets = (j['assets'] as List? ?? const []).cast<Map<String, dynamic>>();
    final apks = assets.where((a) => (a['name'] as String? ?? '').endsWith('.apk')).toList();
    final asset = apks.isEmpty ? null : apks.first;
    final digest = (asset?['digest'] as String? ?? '');
    return ReleaseInfo(
      version: version,
      apkUrl: asset == null ? '' : (asset['browser_download_url'] as String? ?? ''),
      pageUrl: (j['html_url'] as String?) ?? releasesPage,
      sha256Hex: digest.startsWith('sha256:') ? digest.substring(7) : '',
    );
  }

  static bool get inAppInstall => !kIsWeb && platform.supportsInAppInstall;

  static Future<String> download(ReleaseInfo release, void Function(int received, int? total) onProgress) {
    if (!isTrustedDownloadUrl(release.apkUrl)) {
      throw Exception('Tautan unduhan tidak berasal dari GitHub, dibatalkan');
    }
    if (release.sha256Hex.isEmpty) {
      throw Exception('Rilis tidak menyertakan checksum SHA-256, unduhan dibatalkan');
    }
    return platform.downloadFile(release.apkUrl, sha256: release.sha256Hex, maxBytes: maxApkBytes, onProgress: onProgress);
  }

  static Future<bool> install(String path) => platform.installApk(path);
}
