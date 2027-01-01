/// Web build: there is no app-private file, the answer lives in browser storage
/// (handled by shared_preferences) and this layer is a no-op.
Future<String?> readBackupFile() async => null;

Future<void> writeBackupFile(String payload) async {}
