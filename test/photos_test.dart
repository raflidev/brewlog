import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:brewlog/photos.dart';

void main() {
  test('oversized photos are resized and re-encoded as JPEG data URIs', () {
    final big = img.Image(width: 2000, height: 1200);
    img.fill(big, color: img.ColorRgb8(120, 80, 50));
    final bytes = Uint8List.fromList(img.encodePng(big));

    final photo = photoDataFromBytes(bytes);
    expect(photo, isNotNull);
    expect(photo!.startsWith(kPhotoDataPrefix), isTrue);

    final decoded = img.decodeImage(decodePhotoData(photo)!);
    expect(decoded, isNotNull);
    expect(decoded!.width, kPhotoMaxSide);
    expect(decoded.height, lessThanOrEqualTo(kPhotoMaxSide));
  });

  test('small JPEGs pass through untrimmed and decode back to the same bytes', () {
    final small = img.Image(width: 32, height: 24);
    img.fill(small, color: img.ColorRgb8(10, 20, 30));
    final bytes = Uint8List.fromList(img.encodeJpg(small, quality: 80));

    final photo = photoDataFromBytes(bytes);
    expect(photo, kPhotoDataPrefix + base64Encode(bytes));
    expect(decodePhotoData(photo!), bytes);
  });

  test('corrupt image bytes and corrupt data URIs return null', () {
    expect(photoDataFromBytes(Uint8List.fromList([1, 2, 3, 4])), isNull);
    expect(photoDataFromBytes(Uint8List(0)), isNull);
    expect(decodePhotoData('assets/img/gayo.jpg'), isNull);
    expect(decodePhotoData('data:image/jpeg;base64,***'), isNull);
    expect(decodePhotoData('not-a-data-uri'), isNull);
  });
}
