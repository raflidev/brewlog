import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:brewlog/screens/add_bean_screen.dart';
import 'package:brewlog/screens/log_cafe_screen.dart';
import 'package:brewlog/store.dart';
import 'package:brewlog/theme.dart';
import 'package:brewlog/widgets/common.dart';
import 'package:brewlog/widgets/photo_picker.dart';

import 'helpers.dart';

class _FakeImagePicker extends ImagePickerPlatform {
  _FakeImagePicker(this.bytes);
  final Uint8List bytes;
  ImageSource? lastSource;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    lastSource = source;
    return XFile.fromData(bytes, name: 'picked.png', mimeType: 'image/png');
  }
}

void main() {
  setUpAll(loadTestFonts);

  test('photoBytesToDataUri downscales to a jpeg data uri and rejects junk', () {
    final raw = img.encodePng(img.Image(width: 2400, height: 1600));
    final uri = photoBytesToDataUri(raw);
    expect(uri, startsWith('data:image/jpeg;base64,'));
    final decoded = img.decodeImage(base64Decode(uri.split(',').last))!;
    expect(decoded.width, 1200);
    expect(decoded.height, 800);
    expect(() => photoBytesToDataUri(Uint8List.fromList([1, 2, 3])), throwsFormatException);
  });

  testWidgets('bean packaging photo uploads from the gallery', (tester) async {
    usePhoneViewport(tester);
    final bytes = Uint8List.fromList(img.encodePng(img.Image(width: 200, height: 120)));
    final fake = _FakeImagePicker(bytes);
    final previous = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = fake;
    addTearDown(() => ImagePickerPlatform.instance = previous);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    await tester.pumpWidget(StoreScope(store: store, child: MaterialApp(theme: brewLight(), home: const AddBeanScreen())));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_photo_alternate_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(find.text('Take a photo'), findsOneWidget);
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(fake.lastSource, ImageSource.gallery);
    final images = tester.widgetList<NetworkOrAssetImage>(find.byType(NetworkOrAssetImage)).toList();
    expect(images.any((w) => w.path.startsWith('data:image/jpeg;base64,')), isTrue);
  });

  testWidgets('cafe photo uploads from the camera', (tester) async {
    usePhoneViewport(tester);
    final bytes = Uint8List.fromList(img.encodePng(img.Image(width: 160, height: 160)));
    final fake = _FakeImagePicker(bytes);
    final previous = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = fake;
    addTearDown(() => ImagePickerPlatform.instance = previous);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    await tester.pumpWidget(StoreScope(store: store, child: MaterialApp(theme: brewLight(), home: const LogCafeScreen())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();

    expect(fake.lastSource, ImageSource.camera);
    final images = tester.widgetList<NetworkOrAssetImage>(find.byType(NetworkOrAssetImage)).toList();
    expect(images.any((w) => w.path.startsWith('data:image/jpeg;base64,')), isTrue);
  });
}
