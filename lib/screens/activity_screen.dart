import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/charts.dart';
import 'shell.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = context.c;
    final now = DateTime.now();
    final y = now.year;
    final st = streaksOf(store.entries, now);
    final total = yearCups(store.entries, y);
    final jan1 = DateTime(y, 1, 1);
    final daysCount = now.difference(jan1).inDays + 1;
    final days = lastNDays(store.entries, daysCount, now);
    final months = [for (var i = 0; i < now.month; i++) BarDatum(kMonths[i], monthSummary(store.entries, y, i).cups.toDouble(), '${monthSummary(store.entries, y, i).cups}')];
    DayCups best = days.fold(DayCups(now, '', 0), (b, d) => d.cups > b.cups ? d : b);

    return ScreenScaffold(
      header: TopBar(
        title: 'Coffee activity',
        trailing: RoundIconButton(icon: Icons.ios_share_rounded, size: 40),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Eyebrow('YEAR IN COFFEE · $y', green: true),
                const SizedBox(height: 4),
                Text('A year of\ngood mornings.', style: Theme.of(context).textTheme.displayLarge),
              ]),
            ),
            Padding(padding: const EdgeInsets.only(top: 18), child: Pill('$y', leading: Icon(Icons.expand_more_rounded, size: 12, color: c.espresso))),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _statCard(context, 'CUPS THIS YEAR', '$total')),
            const SizedBox(width: 10),
            Expanded(child: _statCard(context, 'LONGEST STREAK', '${st.longest}')),
            const SizedBox(width: 10),
            Expanded(child: _statCard(context, 'CURRENT STREAK', '${st.current}')),
          ]),
          const SizedBox(height: 16),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Daily cups', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
                Text('1 square = 1 day', style: TextStyle(fontSize: 11, color: c.muted)),
              ]),
              const SizedBox(height: 16),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    for (final l in ['Mon', 'Wed', 'Fri'])
                      Padding(padding: const EdgeInsets.only(bottom: 22), child: Text(l, style: TextStyle(fontSize: 9.5, color: c.muted))),
                  ]),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      HeatMonths(days),
                      Heatmap(days, cell: 10, gap: 4, onTap: (d) => openDaySheet(context, d.key)),
                    ]),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const HeatLegend(),
                Text('Tap a day for details', style: TextStyle(fontSize: 11, color: c.muted)),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Month by month', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
                Text('cups', style: TextStyle(fontSize: 11, color: c.muted)),
              ]),
              const SizedBox(height: 8),
              BarsChart(months, height: 130, highlightLast: true),
            ]),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              best.cups > 0 ? '${st.longest}-day streak · Best day ${best.cups} cups on ${shortDay(best.date)}' : '${st.longest}-day streak',
              style: TextStyle(fontSize: 11, color: c.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(BuildContext context, String label, String value) {
    final c = context.c;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: c.muted)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontFamily: kUi, fontSize: 22, fontWeight: FontWeight.w600, color: c.espresso)),
      ]),
    );
  }
}
