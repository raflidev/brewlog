import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Photos are stored inline on the entry as compressed JPEG data URIs. The
/// journal is one JSON document in shared_preferences, so keeping each photo
/// small (resized, quality-limited) is what makes web storage last.
const kMaxPhotosPerEntry = 8;
const kPhotoMaxSide = 960;
const kPhotoJpegQuality = 72;

/// JPEGs already under this size (the picker's own output) are stored as-is;
/// anything larger or in another format is decoded, rotated upright, resized
/// and re-encoded as JPEG.
const _kPassThroughMaxBytes = 160 * 1024;

const kPhotoDataPrefix = 'data:image/jpeg;base64,';

bool _isJpeg(Uint8List bytes) => bytes.length >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;

/// Turns raw picked image bytes into a compact data URI, or null when the
/// bytes are not a readable image.
String? photoDataFromBytes(Uint8List bytes) {
  if (bytes.isEmpty) return null;
  try {
    if (_isJpeg(bytes) && bytes.length <= _kPassThroughMaxBytes) {
      return '$kPhotoDataPrefix${base64Encode(bytes)}';
    }
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final upright = img.bakeOrientation(decoded);
    final w = upright.width;
    final h = upright.height;
    final resized = (w > kPhotoMaxSide || h > kPhotoMaxSide)
        ? (w >= h
            ? img.copyResize(upright, width: kPhotoMaxSide, interpolation: img.Interpolation.average)
            : img.copyResize(upright, height: kPhotoMaxSide, interpolation: img.Interpolation.average))
        : upright;
    final encoded = img.encodeJpg(resized, quality: kPhotoJpegQuality);
    if (encoded.isEmpty) return null;
    return '$kPhotoDataPrefix${base64Encode(encoded)}';
  } catch (_) {
    return null;
  }
}

/// Decodes the inline `data:` payload of a photo reference. Returns null for
/// asset/http paths and for corrupt payloads so callers can show a fallback.
Uint8List? decodePhotoData(String path) {
  if (!path.startsWith('data:')) return null;
  final comma = path.indexOf(',');
  if (comma < 0 || !path.substring(0, comma).contains(';base64')) return null;
  try {
    return base64Decode(path.substring(comma + 1));
  } catch (_) {
    return null;
  }
}
