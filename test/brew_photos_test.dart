import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:brewlog/models.dart';
import 'package:brewlog/photos.dart';
import 'package:brewlog/screens/entry_detail_screen.dart';
import 'package:brewlog/store.dart';
import 'package:brewlog/theme.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadTestFonts);

  testWidgets('a saved brew starts with no photos and can remove one later', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    final entry = store.entries.firstWhere((e) => e.kind == 'brew');

    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(StoreScope(
      store: store,
      child: MaterialApp(theme: brewLight(), home: EntryDetailScreen(entry: entry)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('No photos yet — add one any time.'), findsOneWidget);
    expect(find.text('Add photos'), findsOneWidget);
    expect(find.text('Optional'), findsOneWidget);

    final tiny = img.Image(width: 16, height: 16);
    img.fill(tiny, color: img.ColorRgb8(40, 90, 60));
    final photo = photoDataFromBytes(Uint8List.fromList(img.encodeJpg(tiny)))!;
    store.updateEntry(entry.id, (e) => e.photos = [photo]);
    await tester.pumpAndSettle();

    expect(find.text('1 photo'), findsOneWidget);
    expect(find.bySemanticsLabel('Photo 1'), findsOneWidget);
    expect(find.text('No photos yet — add one any time.'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Remove photo 1'));
    await tester.pumpAndSettle();

    expect(find.text('No photos yet — add one any time.'), findsOneWidget);
    expect(store.entries.firstWhere((e) => e.id == entry.id).photos, isEmpty);
    semantics.dispose();
  });

  testWidgets('a broken photo reference falls back without throwing', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    final brew = store.entries.firstWhere((e) => e.kind == 'brew');
    store.updateEntry(brew.id, (e) => e.photos = ['data:image/jpeg;base64,AAAA']);

    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(StoreScope(
      store: store,
      child: MaterialApp(theme: brewLight(), home: EntryDetailScreen(entry: brew)),
    ));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.broken_image_outlined), findsWidgets);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a brew saved with a photo shows it as the cover', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    final tiny = img.Image(width: 16, height: 16);
    img.fill(tiny, color: img.ColorRgb8(40, 90, 60));
    final photo = photoDataFromBytes(Uint8List.fromList(img.encodeJpg(tiny)))!;
    final brew = Entry(
      id: '',
      kind: 'brew',
      title: 'Kintamani Washed',
      beanId: 'kintamani',
      method: 'V60',
      doseG: 15,
      waterMl: 240,
      price: 9000,
      rating: 4.5,
      at: DateTime.now(),
      image: 'assets/img/brew-gayo.jpg',
      photos: [photo],
    );
    store.addEntry(brew);

    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(StoreScope(
      store: store,
      child: MaterialApp(theme: brewLight(), home: EntryDetailScreen(entry: brew)),
    ));
    await tester.pumpAndSettle();

    expect(find.text('1 photo'), findsOneWidget);
    expect(find.bySemanticsLabel('Photo 1'), findsOneWidget);
    expect(find.text('No photos yet — add one any time.'), findsNothing);
    semantics.dispose();
  });
}
