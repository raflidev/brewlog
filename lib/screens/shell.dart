import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'root_shell.dart';
import 'log_brew_screen.dart';
import 'log_cafe_screen.dart';
import 'add_bean_screen.dart';
import 'entry_detail_screen.dart';
import '../store.dart';

class ScreenScaffold extends StatelessWidget {
  final Widget? header;
  final Widget content;
  final Widget? bottom;
  final double bottomPad;
  const ScreenScaffold({super.key, this.header, required this.content, this.bottom, this.bottomPad = 128});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        bottom: false,
        child: Stack(children: [
          Column(children: [
            if (header != null) header!,
            Expanded(child: SingleChildScrollView(controller: PrimaryScrollController.maybeOf(context), padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPad), child: content)),
          ]),
          if (bottom != null) Positioned(left: 0, right: 0, bottom: 0, child: bottom!),
        ]),
      ),
    );
  }
}

class FloatingNav extends StatelessWidget {
  final int index; // 0 home, 1 beans, 3 journal, 4 insights
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  const FloatingNav({super.key, required this.index, required this.onSelect, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + bottomInset),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 358),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: c.border),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 30, offset: const Offset(0, 12))],
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _NavItem(icon: Icons.home_outlined, label: 'Home', active: index == 0, onTap: () => onSelect(0)),
              _NavItem(icon: Icons.coffee_outlined, label: 'Beans', active: index == 1, onTap: () => onSelect(1)),
              _NavAddButton(onTap: onAdd),
              _NavItem(icon: Icons.menu_book_outlined, label: 'Journal', active: index == 3, onTap: () => onSelect(3)),
              _NavItem(icon: Icons.bar_chart_rounded, label: 'Insights', active: index == 4, onTap: () => onSelect(4)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// One nav target. Carries hover, pressed and focus feedback and tells assistive
/// tech which tab is the current one ("Home, selected").
class _NavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool hovered = false;
  bool focused = false;
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final on = widget.active;
    final tint = pressed
        ? c.primary.withValues(alpha: 0.14)
        : hovered
            ? c.surfaceMuted.withValues(alpha: 0.9)
            : Colors.transparent;
    return Expanded(
      child: FocusableActionDetector(
        onShowHoverHighlight: (v) => setState(() => hovered = v),
        onShowFocusHighlight: (v) => setState(() => focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            widget.onTap();
            return null;
          }),
        },
        child: Semantics(
          button: true,
          selected: on,
          label: on ? '${widget.label}, selected' : widget.label,
          onTap: widget.onTap,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => pressed = true),
            onTapUp: (_) => setState(() => pressed = false),
            onTapCancel: () => setState(() => pressed = false),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: focused ? c.primary : Colors.transparent, width: 2),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 42,
                  height: 34,
                  decoration: BoxDecoration(color: on ? c.primarySoft : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                  child: AnimatedScale(
                    scale: on ? 1.08 : 1,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    child: Icon(widget.icon, size: 20, color: on ? c.primary : c.muted),
                  ),
                ),
                const SizedBox(height: 2),
                Text(widget.label, maxLines: 1, softWrap: false, style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, color: on ? c.primary : c.muted)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The raised add button. Hover lifts its shadow, press shrinks and tints it,
/// keyboard focus rings it.
class _NavAddButton extends StatefulWidget {
  final VoidCallback onTap;
  const _NavAddButton({required this.onTap});

  @override
  State<_NavAddButton> createState() => _NavAddButtonState();
}

class _NavAddButtonState extends State<_NavAddButton> {
  bool hovered = false;
  bool focused = false;
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fill = pressed ? Color.lerp(c.primary, c.onPrimary, 0.18)! : c.primary;
    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => hovered = v),
      onShowFocusHighlight: (v) => setState(() => focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
          widget.onTap();
          return null;
        }),
      },
      child: Semantics(
        button: true,
        label: 'Quick add',
        onTap: widget.onTap,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => pressed = true),
          onTapUp: (_) => setState(() => pressed = false),
          onTapCancel: () => setState(() => pressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: pressed ? 0.94 : 1,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: focused ? Border.all(color: c.onPrimary, width: 3) : null,
                boxShadow: [BoxShadow(color: c.primary.withValues(alpha: hovered ? 0.5 : 0.35), blurRadius: hovered ? 24 : 18, offset: Offset(0, hovered ? 10 : 8))],
              ),
              child: Icon(Icons.add_rounded, size: 24, color: c.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom quick-action sheet ("What are we logging?").
Future<void> openQuickAdd(BuildContext context) async {
  final store = StoreScope.read(context);
  final active = store.beans.where((b) => !b.archived).toList();
  final usualBean = active.isNotEmpty ? active.first : null;
  final lastBrew = store.entries.where((e) => e.kind == 'brew' && e.beanId != null).toList();
  final bean = lastBrew.isNotEmpty ? (store.beans.where((b) => b.id == lastBrew.first.beanId).firstOrNull ?? usualBean) : usualBean;
  await showSheet(context, (ctx) {
    final c = ctx.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Eyebrow('NEW ENTRY'),
      const SizedBox(height: 4),
      Text('What are we logging?', style: Theme.of(ctx).textTheme.headlineMedium),
      const SizedBox(height: 16),
      _option(ctx, Icons.coffee_outlined, c.primary, c.primarySoft, 'Log a Brew', bean != null ? 'Use ${bean.doseG} g from ${bean.name}' : 'Add coffee beans first', trailing: bean != null ? Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(rp(bean.costPerCup), style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
        Text('estimated', style: TextStyle(fontSize: 11, color: c.muted)),
      ]) : null, onTap: () {
        Navigator.pop(ctx);
        if (bean == null) {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddBeanScreen()));
        } else {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => LogBrewScreen(beanId: bean.id)));
        }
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
        Navigator.of(context).popUntil((r) => r.isFirst);
        shell.goJournal('Timeline', day);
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
        NetworkOrAssetImage(entry.cover, width: 52, height: 52, radius: BorderRadius.circular(14)),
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
