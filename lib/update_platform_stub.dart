/// Web / non-IO fallback: the in-app APK installer only exists on Android.
bool get supportsInAppInstall => false;

Future<String> downloadFile(
  String url, {
  required String sha256,
  required int maxBytes,
  required void Function(int received, int? total) onProgress,
}) async {
  throw UnsupportedError('In-app updates are Android-only');
}

Future<bool> installApk(String path) async => false;
