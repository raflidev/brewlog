import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../theme.dart';
import 'common.dart';

/// Largest encoded JPEG kept in the local JSON store (base64 adds ~33%).
const kMaxPhotoBytes = 700 * 1024;
const _maxPhotoSide = 1200;

/// Downscales and re-encodes picked bytes as a JPEG data URI so the photo can
/// live in the local JSON store and render on every platform (web included).
String photoBytesToDataUri(Uint8List raw) {
  final decoded = img.decodeImage(raw);
  if (decoded == null) throw const FormatException('Unsupported image file.');
  final oriented = img.bakeOrientation(decoded);
  img.Image resized = oriented;
  if (oriented.width > _maxPhotoSide || oriented.height > _maxPhotoSide) {
    resized = oriented.width >= oriented.height
        ? img.copyResize(oriented, width: _maxPhotoSide, interpolation: img.Interpolation.average)
        : img.copyResize(oriented, height: _maxPhotoSide, interpolation: img.Interpolation.average);
  }
  for (final quality in const [80, 68, 55, 42]) {
    final encoded = img.encodeJpg(resized, quality: quality);
    if (encoded.length <= kMaxPhotoBytes) {
      return 'data:image/jpeg;base64,${base64Encode(encoded)}';
    }
  }
  throw const FormatException('Photo is too large. Choose a smaller image.');
}

String _friendlyPhotoError(Object error) {
  if (error is FormatException) return error.message;
  final text = error.toString();
  if (text.contains('photo_access_denied') || text.contains('camera_access_denied')) {
    return 'Photo permission was denied.';
  }
  if (text.contains('no_available_camera')) return 'No camera available on this device.';
  if (text.contains('camera_access_restricted')) return 'Camera access is restricted on this device.';
  return 'Could not load the photo.';
}

/// Asks the person whether to pick from the gallery or open the camera, then
/// returns the processed data URI (or null when cancelled/failed).
Future<String?> pickPhoto(BuildContext context, {String title = 'Add a photo'}) async {
  final source = await showSheet<ImageSource>(context, (ctx) {
    final c = ctx.c;
    Widget option(IconData icon, String label, String sub, ImageSource value) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CardBox(
            onTap: () => Navigator.pop(ctx, value),
            child: Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle), child: Icon(icon, size: 20, color: c.primary)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(label, style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
                  Text(sub, style: TextStyle(fontSize: 11.5, color: c.muted)),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: c.muted),
            ]),
          ),
        );
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(ctx).textTheme.headlineMedium),
      const SizedBox(height: 6),
      Text('Choose a photo from your gallery or take a new one with the camera.', style: TextStyle(fontSize: 12.5, height: 1.4, color: c.muted)),
      const SizedBox(height: 16),
      option(Icons.photo_library_outlined, 'Choose from gallery', 'Pick an existing photo', ImageSource.gallery),
      option(Icons.photo_camera_outlined, 'Take a photo', 'Open the camera', ImageSource.camera),
    ]);
  });
  if (source == null) return null;
  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 88,
    );
    if (file == null) return null;
    return photoBytesToDataUri(await file.readAsBytes());
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(_friendlyPhotoError(error)), behavior: SnackBarBehavior.floating),
      );
    }
    return null;
  }
}
