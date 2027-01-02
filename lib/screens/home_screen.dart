import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/charts.dart';
import 'root_shell.dart';
import 'shell.dart';
import 'activity_screen.dart';
import 'bean_detail_screen.dart';
import 'log_brew_screen.dart';
import 'log_cafe_screen.dart';
import 'add_bean_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = context.c;
    final now = DateTime.now();
    final sum = monthSummary(store.entries, now.year, now.month);
    final st = streaksOf(store.entries, now);
    final days = lastNDays(store.entries, 91, now);
    final activeBeans = store.beans.where((b) => !b.archived).toList();
    final firstName = store.settings.name.trim().split(' ').first;

    return ScreenScaffold(
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          Row(children: [
            Container(width: 28, height: 28, decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle), child: Icon(Icons.coffee_rounded, size: 14, color: c.onPrimary)),
            const SizedBox(width: 10),
            Eyebrow(dayEyebrow(now)),
            const Spacer(),
            Semantics(
              button: true,
              label: 'Settings',
              child: InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                customBorder: const CircleBorder(),
                child: ClipOval(child: Image.asset('assets/img/avatar.jpg', width: 40, height: 40, fit: BoxFit.cover)),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text('Time for a brew.', style: Theme.of(context).textTheme.displayLarge)),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Pill('${st.current} days', tone: PillTone.green, leading: Icon(Icons.local_fire_department_rounded, size: 12, color: c.primary)),
            ),
          ]),
          const SizedBox(height: 6),
          Text('${greeting(now)}, ${firstName.isEmpty ? 'friend' : firstName}. The kettle is already warm.', style: TextStyle(fontSize: 13.5, color: c.muted)),
          const SizedBox(height: 20),
          _Overview(sum: sum, monthLabel: kMonthsLong[now.month - 1].toUpperCase(), onInsights: () => shell.go(3)),
          const SizedBox(height: 16),
          _ActivityCard(days: days, streak: st, year: now.year),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _QuickAction(primary: true, icon: Icons.coffee_outlined, label: 'Log a Brew', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LogBrewScreen())))),
            const SizedBox(width: 10),
            Expanded(child: _QuickAction(icon: Icons.camera_alt_outlined, label: 'Log a Café', color: c.caramel, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LogCafeScreen())))),
            const SizedBox(width: 10),
            Expanded(child: _QuickAction(icon: Icons.inventory_2_outlined, label: 'Add Coffee Beans', color: c.primary, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddBeanScreen())))),
          ]),
          const SizedBox(height: 24),
          SectionHead('Your beans', badges: [Pill('${activeBeans.length} active', tone: PillTone.green)], linkLabel: 'Manage →', onLink: () => shell.go(1)),
          if (activeBeans.isEmpty)
            CardBox(
              child: Row(children: [
                Icon(Icons.inventory_2_outlined, size: 20, color: c.muted),
                const SizedBox(width: 10),
                Expanded(child: Text('No beans yet. Add your first bag to start tracking stock.', style: TextStyle(fontSize: 12.5, height: 1.4, color: c.muted))),
              ]),
            )
          else
            SizedBox(
              // 206 leaves room for the bean card's own content (image, name,
              // progress bar, stock row) at the default text size.
              height: 206,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: activeBeans.length > 4 ? 4 : activeBeans.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) => _BeanCard(bean: activeBeans[i], onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BeanDetailScreen(beanId: activeBeans[i].id)))),
              ),
            ),
          const SizedBox(height: 24),
          SectionHead('Recent brews', linkLabel: 'See journal →', onLink: () => shell.goJournal('Timeline', null)),
          if (store.entries.isEmpty)
            CardBox(
              child: Row(children: [
                Icon(Icons.coffee_outlined, size: 20, color: c.muted),
                const SizedBox(width: 10),
                Expanded(child: Text('No brews or café cups yet. Tap + or a quick action to log your first cup.', style: TextStyle(fontSize: 12.5, height: 1.4, color: c.muted))),
              ]),
            )
          else
            SizedBox(
              height: 200,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: store.entries.length > 6 ? 6 : store.entries.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) => _RecentCard(entry: store.entries[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  final MonthSummary sum;
  final String monthLabel;
  final VoidCallback onInsights;
  const _Overview({required this.sum, required this.monthLabel, required this.onInsights});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final light = Colors.white.withValues(alpha: 0.72);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(colors: [Color(0xFF2A6A4D), Color(0xFF1C4F38)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: c.primary.withValues(alpha: 0.28), blurRadius: 26, offset: const Offset(0, 12))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('$monthLabel · MONTHLY OVERVIEW', style: TextStyle(fontFamily: kUi, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 1.3, color: light))),
          InkWell(
            onTap: onInsights,
            customBorder: const CircleBorder(),
            child: Container(width: 32, height: 32, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle), child: const Icon(Icons.trending_up_rounded, size: 16, color: Color(0xFFEAF4EC))),
          ),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text('${sum.cups}', style: const TextStyle(fontFamily: kUi, fontSize: 48, height: 1, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -1)),
              const SizedBox(width: 6),
              const Text('cups', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white)),
            ]),
            const SizedBox(height: 4),
            Text('this month', style: TextStyle(fontFamily: kUi, fontSize: 11, color: light)),
          ]),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('TOTAL COFFEE COST', style: TextStyle(fontFamily: kUi, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.2, color: light)),
            const SizedBox(height: 2),
            Text(rp(sum.total), style: const TextStyle(fontFamily: kUi, fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
            Text('${rp(sum.avgPerCup)} / cup', style: TextStyle(fontFamily: kUi, fontSize: 11, color: light)),
          ]),
        ]),
        Container(height: 1, margin: const EdgeInsets.symmetric(vertical: 14), color: Colors.white.withValues(alpha: 0.16)),
        Row(children: [
          Expanded(child: _ovCol('HOME BREW', rp(sum.homeCost), light)),
          Expanded(child: _ovCol('CAFÉ', rp(sum.cafeCost), light)),
          Expanded(child: _ovCol('BEANS USED', '${sum.beansUsed} g', light)),
        ]),
      ]),
    );
  }

  Widget _ovCol(String l, String v, Color light) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l, style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: light)),
        const SizedBox(height: 3),
        Text(v, style: const TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
      ]);
}

class _ActivityCard extends StatelessWidget {
  final List<DayCups> days;
  final Streaks streak;
  final int year;
  const _ActivityCard({required this.days, required this.streak, required this.year});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return CardBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Coffee activity', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
          Pill('Last 3 months'),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.local_fire_department_rounded, size: 13, color: c.primary),
          const SizedBox(width: 5),
          Text('${streak.current}-day streak', style: TextStyle(fontFamily: kUi, fontSize: 11.5, fontWeight: FontWeight.w600, color: c.espresso)),
          const SizedBox(width: 6),
          Text('·', style: TextStyle(color: c.muted, fontSize: 11.5)),
          const SizedBox(width: 6),
          Text('Longest ${streak.longest} days', style: TextStyle(fontSize: 11.5, color: c.muted)),
          const Spacer(),
          InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ActivityScreen())),
            child: Row(children: [
              Text('Expand', style: TextStyle(fontFamily: kUi, fontSize: 11.5, fontWeight: FontWeight.w600, color: c.primary)),
              const SizedBox(width: 2),
              Icon(Icons.north_east_rounded, size: 12, color: c.primary),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        HeatMonths(days, colWidth: 19),
        Heatmap(days, cell: 15, gap: 4, onTap: (d) => openDaySheet(context, d.key)),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const HeatLegend(),
          Text('Tap a day for details', style: TextStyle(fontSize: 11, color: c.muted)),
        ]),
      ]),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final bool primary;
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const _QuickAction({this.primary = false, required this.icon, required this.label, this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = primary ? c.onPrimary : (color ?? c.espresso);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 96,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        decoration: BoxDecoration(
          color: primary ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: primary ? c.primary : c.border),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 21, color: fg),
          const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontFamily: kUi, fontSize: 11.5, height: 1.25, fontWeight: FontWeight.w600, color: fg)),
        ]),
      ),
    );
  }
}

class _BeanCard extends StatelessWidget {
  final Bean bean;
  final VoidCallback onTap;
  const _BeanCard({required this.bean, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 248,
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: c.border), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 4))]),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 100,
            child: Stack(fit: StackFit.expand, children: [
              NetworkOrAssetImage(bean.image),
              Positioned(left: 10, top: 10, child: Pill('${bean.remainingG.round()} g left', tone: PillTone.glass)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(bean.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kUi, fontSize: 15.5, fontWeight: FontWeight.w600, color: c.espresso))),
                Text(rp(bean.costPerCup), style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.primary)),
              ]),
              const SizedBox(height: 2),
              Text('${bean.roastery} · ${bean.origin.split(',').first}', style: TextStyle(fontSize: 11.5, color: c.muted)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(value: bean.remainingPct, minHeight: 5, backgroundColor: c.surfaceMuted, valueColor: AlwaysStoppedAnimation(c.primary)),
              ),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${bean.remainingG.round()} g left', style: TextStyle(fontSize: 11.5, color: c.muted)),
                Text('${bean.cupsLeft} servings', style: TextStyle(fontSize: 11.5, color: c.muted)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  final Entry entry;
  const _RecentCard({required this.entry});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      onTap: () => openEntry(context, entry),
      child: Container(
        width: 160,
        height: 200,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 14, offset: const Offset(0, 6))]),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [
          NetworkOrAssetImage(entry.cover),
          DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, const Color(0xE00A110C)]))),
          Positioned(top: 10, right: 10, child: Pill(rp(entry.price), tone: PillTone.glass)),
          Positioned(left: 12, right: 12, bottom: 12, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: entry.kind == 'brew' ? const Color(0xFF7FC79A) : c.caramel, shape: BoxShape.circle)),
              const SizedBox(width: 5),
              Text(entry.kind == 'brew' ? 'HOME BREW' : 'CAFÉ', style: TextStyle(fontFamily: kUi, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: Colors.white.withValues(alpha: 0.9))),
            ]),
            const SizedBox(height: 3),
            Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: kUi, fontSize: 14.5, fontWeight: FontWeight.w600, color: Colors.white)),
            Text('${entry.kind == 'brew' ? entry.method : entry.cafe} · ${shortDay(entry.at)}', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.78))),
          ])),
        ]),
      ),
    );
  }
}
