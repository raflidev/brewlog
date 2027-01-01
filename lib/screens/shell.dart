import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'beans_screen.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'journal_screen.dart';
import 'log_brew_screen.dart';
import 'log_cafe_screen.dart';
import 'add_bean_screen.dart';
import 'entry_detail_screen.dart';
import '../store.dart';

/// Tab-level navigation. A cross fade with a hair of scale, no zoom, and no
/// route stacking: switching tabs should feel like turning a page, not a pop.
Route<T> fadeThroughRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

void goTab(BuildContext context, Widget page) {
  Navigator.of(context).pushAndRemoveUntil(fadeThroughRoute(page), (r) => false);
}

class ScreenScaffold extends StatelessWidget {
  final Widget? header;
  final Widget content;
  final Widget? bottom;
  final bool withStatusBar;
  final double bottomPad;
  const ScreenScaffold({super.key, this.header, required this.content, this.bottom, this.withStatusBar = true, this.bottomPad = 128});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            if (withStatusBar) const StatusBar(),
            if (header != null) header!,
            Expanded(child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPad), child: content)),
          ]),
          if (bottom != null) Positioned(left: 0, right: 0, bottom: 0, child: bottom!),
        ]),
      ),
    );
  }
}

class FloatingNav extends StatelessWidget {
  final int index; // 0 home, 1 beans, 3 journal, 4 insights
  final VoidCallback onAdd;
  const FloatingNav({super.key, required this.index, required this.onAdd});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget item(int i, IconData icon, String label, Widget page) {
      final on = i == index;
      return Expanded(
        child: InkWell(
          onTap: () => goTab(context, page),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 42,
              height: 34,
              decoration: BoxDecoration(color: on ? c.primarySoft : Colors.transparent, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: on ? c.primary : c.muted),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, color: on ? c.primary : c.muted)),
          ]),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 12 + MediaQuery.of(context).padding.bottom * 0.0),
      child: Center(
        child: Container(
          width: 358,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: c.border),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 30, offset: const Offset(0, 12))],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            item(0, Icons.home_outlined, 'Home', const HomeScreen()),
            item(1, Icons.coffee_outlined, 'Beans', const BeansScreen()),
            Semantics(
              button: true,
              label: 'Quick add',
              child: InkWell(
                onTap: onAdd,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle, boxShadow: [BoxShadow(color: c.primary.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8))]),
                  child: Icon(Icons.add_rounded, size: 24, color: c.onPrimary),
                ),
              ),
            ),
            item(3, Icons.menu_book_outlined, 'Journal', const JournalScreen()),
            item(4, Icons.bar_chart_rounded, 'Insights', const InsightsScreen()),
          ]),
        ),
      ),
    );
  }
}

/// Bottom quick-action sheet ("What are we logging?").
Future<void> openQuickAdd(BuildContext context) async {
  final store = StoreScope.read(context);
  final usualBean = store.beans.firstWhere((b) => !b.archived);
  final lastBrew = store.entries.where((e) => e.kind == 'brew' && e.beanId != null).toList();
  final bean = lastBrew.isNotEmpty ? (store.beans.where((b) => b.id == lastBrew.first.beanId).firstOrNull ?? usualBean) : usualBean;
  await showSheet(context, (ctx) {
    final c = ctx.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Eyebrow('NEW ENTRY'),
      const SizedBox(height: 4),
      Text('What are we logging?', style: Theme.of(ctx).textTheme.headlineMedium),
      const SizedBox(height: 16),
      _option(ctx, Icons.coffee_outlined, c.primary, c.primarySoft, 'Log a Brew', 'Use ${bean.doseG} g from ${bean.name}', trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(rp(bean.costPerCup), style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
        Text('estimated', style: TextStyle(fontSize: 11, color: c.muted)),
      ]), onTap: () {
        Navigator.pop(ctx);
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => LogBrewScreen(beanId: bean.id)));
      }),
      const SizedBox(height: 10),
      _option(ctx, Icons.camera_alt_outlined, c.caramel, c.caramelSoft, 'Log Café Coffee', 'Capture a café moment', onTap: () {
        Navigator.pop(ctx);
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LogCafeScreen()));
      }),
      const SizedBox(height: 10),
      _option(ctx, Icons.inventory_2_outlined, c.primary, c.primarySoft, 'Add Coffee Beans', 'Restock your shelf', onTap: () {
        Navigator.pop(ctx);
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddBeanScreen()));
      }),
      const SizedBox(height: 16),
      Text('Brews deduct beans from your stock automatically.', style: TextStyle(fontSize: 11, color: c.muted)),
    ]);
  });
}

Widget _option(BuildContext ctx, IconData icon, Color fg, Color bg, String title, String sub, {Widget? trailing, VoidCallback? onTap}) {
  final c = ctx.c;
  return CardBox(
    onTap: onTap,
    child: Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Icon(icon, size: 20, color: fg)),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
          Text(sub, style: TextStyle(fontSize: 11.5, color: c.muted)),
        ]),
      ),
      trailing ?? Icon(Icons.chevron_right_rounded, color: c.muted),
    ]),
  );
}

/// Day detail bottom sheet (from heatmap tap).
Future<void> openDaySheet(BuildContext context, String day) async {
  final store = StoreScope.read(context);
  final date = DateTime.parse(day);
  await showSheet(context, (ctx) {
    final c = ctx.c;
    final list = store.entries.where((e) => dayKey(e.at) == day).toList()..sort((a, b) => b.at.compareTo(a.at));
    final cups = list.fold<int>(0, (n, e) => n + e.cups);
    final total = list.fold<double>(0, (s, e) => s + e.price);
    final home = list.where((e) => e.kind == 'brew').toList();
    final cafe = list.where((e) => e.kind == 'cafe').toList();
    const words = ['zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten'];
    final word = cups < words.length ? words[cups] : '$cups';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Eyebrow(dayEyebrow(date))),
        Semantics(button: true, label: 'Close', child: InkWell(onTap: () => Navigator.pop(ctx), child: Icon(Icons.close_rounded, size: 18, color: c.muted))),
      ]),
      const SizedBox(height: 8),
      Text(list.isEmpty ? 'A quiet day.' : '$word-cup day.', style: Theme.of(ctx).textTheme.headlineMedium),
      const SizedBox(height: 16),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('$cups', style: TextStyle(fontFamily: kUi, fontSize: 44, height: 1, fontWeight: FontWeight.w700, color: c.espresso)),
        const SizedBox(width: 8),
        Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(cups == 1 ? 'cup' : 'cups', style: TextStyle(fontSize: 11, color: c.muted))),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const Eyebrow('TOTAL DAY COST'),
          Text(rp(total), style: TextStyle(fontFamily: kUi, fontSize: 20, fontWeight: FontWeight.w700, color: c.espresso)),
        ]),
      ]),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Eyebrow('Home brew'),
          Text('${rp(home.fold<double>(0, (s, e) => s + e.price))} · ${cupsText(home.length)}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
        ])),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Eyebrow('Café'),
          Text('${rp(cafe.fold<double>(0, (s, e) => s + e.price))} · ${cupsText(cafe.fold<int>(0, (n, e) => n + e.cups))}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
        ])),
      ]),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Coffee entries', style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
        Text('${list.length} logged', style: TextStyle(fontSize: 11, color: c.muted)),
      ]),
      const SizedBox(height: 8),
      for (final e in list) Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: EntryRow(entry: e, onTap: () {
          Navigator.pop(ctx);
          openEntry(context, e);
        }),
      ),
      const SizedBox(height: 8),
      Btn(label: 'Open this day in journal', block: true, onTap: () {
        Navigator.pop(ctx);
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => JournalScreen(initialTab: 'Timeline', day: day)));
      }),
    ]);
  });
}

/// Compact journal entry row.
class EntryRow extends StatelessWidget {
  final Entry entry;
  final VoidCallback? onTap;
  const EntryRow({super.key, required this.entry, this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return CardBox(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      radius: 18,
      child: Row(children: [
        NetworkOrAssetImage(entry.image, width: 52, height: 52, radius: BorderRadius.circular(14)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: entry.kind == 'brew' ? c.primary : c.caramel, shape: BoxShape.circle)),
              const SizedBox(width: 5),
              Text(entry.kind == 'brew' ? 'HOME BREW' : 'CAFÉ', style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: entry.kind == 'brew' ? c.primary : c.caramel)),
            ]),
            Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kUi, fontSize: 14.5, fontWeight: FontWeight.w600, color: c.espresso)),
            Text('${entry.kind == 'brew' ? (entry.method ?? 'Brew') : (entry.cafe ?? 'Café')} · ${timeLabel(entry.at)}', style: TextStyle(fontSize: 11.5, color: c.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(rp(entry.price), style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
          Stars(entry.rating),
        ]),
      ]),
    );
  }
}

void openEntry(BuildContext context, Entry e) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => EntryDetailScreen(entry: e)));
}
