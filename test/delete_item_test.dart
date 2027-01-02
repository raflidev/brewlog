import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:brewlog/models.dart';
import 'package:brewlog/screens/bean_detail_screen.dart';
import 'package:brewlog/screens/entry_detail_screen.dart';
import 'package:brewlog/store.dart';
import 'package:brewlog/theme.dart';
import 'package:brewlog/widgets/delete_item.dart';

import 'helpers.dart';

Bean _bean() => Bean(
  id: 'b1',
  name: 'Gayo Natural',
  roastery: 'Sagara Roastery',
  origin: 'Aceh, Indonesia',
  roast: 'Medium',
  process: 'Natural',
  price: 100000,
  weightG: 100,
  doseG: 10,
  purchased: '2026-01-01',
  roasted: '2026-01-01',
  notes: 'Dark chocolate',
  image: 'assets/img/gayo.jpg',
  remainingG: 70,
);

Entry _entry() => Entry(
  id: 'e1',
  kind: 'brew',
  title: 'Gayo Natural',
  beanId: 'b1',
  method: 'V60',
  doseG: 10,
  waterMl: 160,
  tempC: 92,
  time: '2:30',
  grind: 'Medium-fine',
  ratio: '1:16',
  price: 10000,
  rating: 4.5,
  notes: 'Balanced',
  at: DateTime(2026, 1, 1, 8, 0),
  image: 'assets/img/brew-gayo.jpg',
);

void main() {
  setUpAll(loadTestFonts);

  testWidgets('DeleteItemButton asks for confirmation before deleting', (tester) async {
    usePhoneViewport(tester);
    var deleted = 0;
    await tester.pumpWidget(MaterialApp(
      theme: brewLight(),
      home: Scaffold(
        body: DeleteItemButton(
          label: 'Delete item',
          title: 'Delete this item?',
          message: 'This cannot be undone.',
          onDelete: () => deleted += 1,
        ),
      ),
    ));

    await tester.tap(find.text('Delete item'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this item?'), findsOneWidget);
    expect(find.text('This cannot be undone.'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(deleted, 0);
    expect(find.text('Delete this item?'), findsNothing);

    await tester.tap(find.text('Delete item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deleted, 1);
  });

  testWidgets('deleting a bean from its detail screen can be undone', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    final bean = store.addBean(_bean());

    await tester.pumpWidget(StoreScope(
      store: store,
      child: MaterialApp(
        theme: brewLight(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BeanDetailScreen(beanId: bean.id)),
                ),
                child: const Text('open bean'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open bean'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Delete bean'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete bean'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Gayo Natural?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(store.beans, isEmpty);
    expect(find.text('open bean'), findsOneWidget);
    expect(find.text('Bean deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.beans.single.name, 'Gayo Natural');
  });

  testWidgets('deleting an entry from the detail screen can be undone', (tester) async {
    usePhoneViewport(tester);
    SharedPreferences.setMockInitialValues({});
    final store = AppStore(backupFile: const NoBackupFile());
    await store.init();
    store.addBean(_bean());
    store.addEntry(_entry());
    final entry = store.entries.first;

    await tester.pumpWidget(StoreScope(
      store: store,
      child: MaterialApp(
        theme: brewLight(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EntryDetailScreen(entry: entry)),
                ),
                child: const Text('open entry'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open entry'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Delete Gayo Natural?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(store.entries, isEmpty);
    expect(find.text('open entry'), findsOneWidget);
    expect(find.text('Entry deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.entries.single.title, 'Gayo Natural');
  });
}
