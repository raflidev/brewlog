import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:brewlog/screens/root_shell.dart';
import 'package:brewlog/store.dart';
import 'package:brewlog/theme.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadTestFonts);

  Future<void> boot(WidgetTester tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    // The auth gate is bypassed here: these tests cover the shell itself.
    await tester.pumpWidget(StoreScope(store: store, child: MaterialApp(theme: brewLight(), home: const RootShell())));
    await tester.pumpAndSettle();
  }

  testWidgets('nav exposes the active tab and switches on tap', (tester) async {
    final semantics = tester.ensureSemantics();
    await boot(tester);

    expect(find.bySemanticsLabel('Home, selected'), findsOneWidget);
    expect(find.bySemanticsLabel('Beans, selected'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Beans'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Beans, selected'), findsOneWidget);
    expect(find.bySemanticsLabel('Home, selected'), findsNothing);
    semantics.dispose();
  });

  testWidgets('back from a secondary tab returns to Home first', (tester) async {
    final semantics = tester.ensureSemantics();
    await boot(tester);

    await tester.tap(find.bySemanticsLabel('Insights'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Insights, selected'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // The back press moved to Home instead of leaving the app.
    expect(find.bySemanticsLabel('Home, selected'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('hidden tabs actually finish fading out', (tester) async {
    final semantics = tester.ensureSemantics();
    await boot(tester);

    await tester.tap(find.bySemanticsLabel('Beans'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pumpAndSettle();

    // A muted ticker used to freeze the outgoing page at opacity 1, leaving
    // Beans painted on top of Home while the nav said Home.
    final pageFades = find.descendant(of: find.byType(RootShell), matching: find.byType(FadeTransition));
    final opaque = tester.widgetList<FadeTransition>(pageFades).where((f) => f.opacity.value > 0.99).length;
    expect(opaque, 1);
    semantics.dispose();
  });

  testWidgets('re-tapping the active tab scrolls its page back to the top', (tester) async {
    final semantics = tester.ensureSemantics();
    await boot(tester);

    final vertical = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .firstWhere((s) => s.position.axisDirection == AxisDirection.down && s.position.pixels == 0 && s.position.maxScrollExtent > 0);

    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(vertical.position.pixels, greaterThan(0));

    await tester.tap(find.bySemanticsLabel('Home, selected'));
    await tester.pumpAndSettle();

    expect(vertical.position.pixels, 0);
    semantics.dispose();
  });
}
