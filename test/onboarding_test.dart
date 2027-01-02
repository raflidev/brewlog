import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:brewlog/main.dart';
import 'package:brewlog/store.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadTestFonts);

  testWidgets('empty install asks for name and email before opening the shell', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();

    await tester.pumpWidget(BrewlogApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('First, a little about you.'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).at(0), 'Ayu Lestari');
    await tester.enterText(find.byType(TextField).at(1), 'not-an-email');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('First, a little about you.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'ayu@example.com');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Time for a brew.'), findsOneWidget);
    expect(find.text('No beans yet. Add your first bag to start tracking stock.'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString('brewlog-v1')!) as Map<String, dynamic>;
    expect(saved['settings'], containsPair('name', 'Ayu Lestari'));
    expect(saved['settings'], containsPair('email', 'ayu@example.com'));
    expect(saved['beans'], isEmpty);
    expect(saved['entries'], isEmpty);
  });
}
