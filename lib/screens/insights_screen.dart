import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'shell.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});
  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  late DateTime cursor;
  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    cursor = DateTime(n.year, n.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = context.c;
    final now = DateTime.now();
    final y = cursor.year, m = cursor.month;
    final sum = monthSummary(store.entries, y, m);
    final prevDate = DateTime(y, m - 1, 1);
    final prev = monthSummary(store.entries, prevDate.year, prevDate.month);
    final beansBought = store.beans.where((b) {
      final d = DateTime.parse(b.purchased);
      return d.year == y && d.month == m;
    }).fold<double>(0, (s, b) => s + b.price);
    final cashOut = beansBought + sum.cafeCost;
    final budget = store.settings.budget;
    final usedPct = budget > 0 ? cashOut / budget * 100 : 0.0;
    final daysInMonth = DateTime(y, m + 1, 0).day;
    final isCurrent = y == now.year && m == now.month;
    final daysPassed = isCurrent ? now.day : daysInMonth;
    final daysLeft = (daysInMonth - daysPassed).clamp(0, 31);
    final monthPassedPct = (daysPassed / daysInMonth * 100).round();
    final cafeCups = sum.cafeCups;
    final homeCups = sum.home.length;
    final avgCafe = cafeCups > 0 ? sum.cafeCost / cafeCups : 0.0;
    final avgHome = homeCups > 0 ? sum.homeCost / homeCups : 0.0;
    final savings = (homeCups * avgCafe - sum.homeCost).clamp(0, 1e12).toDouble();
    final spent = sum.total;
    final cafePct = spent > 0 ? (sum.cafeCost / spent * 100).round() : 0;
    final six = monthTotals(store.entries, 6, cursor);
    final spendValues = six.map((x) => x.total).toList();
    const labels = <String>[];
    final spendLabels = six.map((x) => x.label).toList();
    final spendDiff = prev.total > 0 ? (sum.total - prev.total) / prev.total * 100 : 0.0;
    final last7 = lastNDays(store.entries, 7, cursor).map((d) => BarDatum(kDays[d.date.weekday - 1][0], d.cups.toDouble())).toList();
    final monthCups = six.map((x) => BarDatum(x.label[0], x.cups.toDouble())).toList();
    final beansTop = topBeans(store.entries, y, m, store.beans);
    final methods = topMethods(store.entries, y, m);
    final cafes = topCafes(store.entries, y, m);
    final maxBean = beansTop.isEmpty ? 1 : beansTop.map((b) => b.count).reduce((a, b) => a > b ? a : b);
    final methodColors = [c.primary, c.sage, c.caramel, c.heat3, c.heat1];
    final ytd = yearCups(store.entries, y);
    labels.toString();

    return ScreenScaffold(
      bottom: FloatingNav(index: 4, onAdd: () => openQuickAdd(context)),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 14),
        Eyebrow('INSIGHTS · ${kMonthsLong[m - 1].toUpperCase()} $y', green: true),
        const SizedBox(height: 4),
        Text('Coffee, in numbers.', style: Theme.of(context).textTheme.displayLarge),
        const SizedBox(height: 8),
        Text('What you spent, what you drank, and what staying in saved you.', style: TextStyle(fontSize: 13.5, color: c.muted)),
        const SizedBox(height: 12),
        Row(children: [
          RoundIconButton(icon: Icons.chevron_left_rounded, size: 32, label: 'Previous month', onTap: () => setState(() => cursor = DateTime(y, m - 1, 1))),
          const SizedBox(width: 8),
          Pill('${kMonths[m - 1]} $y'),
          const SizedBox(width: 8),
          RoundIconButton(icon: Icons.chevron_right_rounded, size: 32, label: 'Next month', onTap: () => setState(() => cursor = DateTime(y, m + 1, 1))),
        ]),
        const SizedBox(height: 16),
        // budget
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Eyebrow('MONTHLY COFFEE BUDGET'),
                  const SizedBox(height: 6),
                  Text(rp(cashOut), style: TextStyle(fontFamily: kUi, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: c.espresso)),
                  Text('actual cash out this month', style: TextStyle(fontSize: 11, color: c.muted)),
                ]),
              ),
              Column(children: [
                Donut(pct: usedPct.clamp(0, 100).toDouble(), label: '${usedPct.toStringAsFixed(1)}%', size: 88, color: c.primary, track: c.primarySoft, labelSize: 13),
                const SizedBox(height: 4),
                Text(daysLeft == 0 ? 'Month complete' : '$daysLeft days left in ${kMonths[m - 1]}', style: TextStyle(fontSize: 10.5, color: c.muted)),
              ]),
            ]),
            const SizedBox(height: 14),
            ClipRRect(borderRadius: BorderRadius.circular(999), child: LinearProgressIndicator(value: (usedPct / 100).clamp(0, 1).toDouble(), minHeight: 6, backgroundColor: c.surfaceMuted, valueColor: AlwaysStoppedAnimation(c.primary))),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${rp((budget - cashOut).clamp(0, 1e12))} left', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('of ${rp(budget)}', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 4),
            Text('$monthPassedPct% of month passed', style: TextStyle(fontSize: 11, color: c.muted)),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _stat('AVG / DAY', rp(cashOut / (daysPassed < 1 ? 1 : daysPassed)))),
          const SizedBox(width: 10),
          Expanded(child: _stat('AVG / CUP', rp(sum.avgPerCup))),
          const SizedBox(width: 10),
          Expanded(child: _stat('HOME SAVINGS', rp(savings), green: true, smallLabel: true)),
        ]),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Eyebrow('ACTUAL CASH OUT'),
                Text(rp(cashOut), style: TextStyle(fontFamily: kUi, fontSize: 20, fontWeight: FontWeight.w700, color: c.espresso)),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Beans bought ${rp(beansBought)}', style: TextStyle(fontSize: 11.5, color: c.muted)),
                Text('Café visits ${rp(sum.cafeCost)}', style: TextStyle(fontSize: 11.5, color: c.muted)),
              ]),
            ]),
            const SizedBox(height: 10),
            StackBar([(label: 'beans', value: beansBought, color: c.primary), (label: 'cafe', value: sum.cafeCost, color: c.caramel)]),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Eyebrow('CONSUMED COFFEE VALUE'),
                Text(rp(spent), style: TextStyle(fontFamily: kUi, fontSize: 20, fontWeight: FontWeight.w700, color: c.espresso)),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Home brews ${rp(sum.homeCost)}', style: TextStyle(fontSize: 11.5, color: c.muted)),
                Text('Café cups ${rp(sum.cafeCost)}', style: TextStyle(fontSize: 11.5, color: c.muted)),
              ]),
            ]),
            const SizedBox(height: 10),
            StackBar([(label: 'home', value: sum.homeCost, color: c.primary), (label: 'cafe', value: sum.cafeCost, color: c.caramel)]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(12)),
              child: Text('Bags are counted once when bought. Home brews use the cost of beans consumed, so the same rupiah is never counted twice.', style: TextStyle(fontSize: 11, height: 1.45, color: c.muted)),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Monthly spending', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
              Pill('${spendDiff <= 0 ? '−' : '+'}${spendDiff.abs().toStringAsFixed(1)}% vs ${six.length > 1 ? six[six.length - 2].label : 'prev'}', tone: PillTone.green),
            ]),
            const SizedBox(height: 14),
            SizedBox(height: 110, child: CustomPaint(painter: LineChartPainter(spendValues, c.primary, c.primarySoft), child: const SizedBox.expand())),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [for (final l in spendLabels) Text(l, style: TextStyle(fontSize: 10, color: c.muted))]),
          ]),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Home brew vs café', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('${kMonths[m - 1]} split', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Column(children: [
                Donut(pct: cafePct.toDouble(), label: '$cafePct%', size: 106, color: c.caramel, track: c.primary, labelSize: 16),
                const SizedBox(height: 4),
                Text('café', style: TextStyle(fontSize: 11, color: c.muted)),
              ]),
              const SizedBox(width: 18),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Home brew', style: TextStyle(fontSize: 11.5, color: c.muted)),
                    Text(rp(sum.homeCost), style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
                  ]),
                  Text(cupsText(homeCups), style: TextStyle(fontSize: 11, color: c.muted)),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Café', style: TextStyle(fontSize: 11.5, color: c.muted)),
                    Text(rp(sum.cafeCost), style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
                  ]),
                  Text(cupsText(cafeCups), style: TextStyle(fontSize: 11, color: c.muted)),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(14)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Home brews cover ${100 - cafePct}% of the spend', style: TextStyle(fontSize: 11.5, color: c.espresso)),
                const SizedBox(height: 2),
                Text('More cups, less money', style: TextStyle(fontFamily: kUi, fontSize: 11.5, fontWeight: FontWeight.w600, color: c.primary)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: c.caramelSoft, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Home-brew savings', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('This month', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 6),
            Text(rp(savings), style: TextStyle(fontFamily: kUi, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: c.espresso)),
            Text('kept in your pocket', style: TextStyle(fontSize: 11, color: c.muted)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Eyebrow('Avg home brew'),
                Text(rp(avgHome), style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
              ])),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Eyebrow('Avg café coffee'),
                Text(rp(avgCafe), style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
              ])),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${rp((avgCafe - avgHome).abs())} less per cup at home', style: TextStyle(fontSize: 11, color: c.muted)),
              Text('$homeCups × cafés avoided', style: TextStyle(fontFamily: kUi, fontSize: 11.5, fontWeight: FontWeight.w600, color: c.espresso)),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: CardBox(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Daily cups', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
                  Text('${last7.last.value.round()} today', style: TextStyle(fontSize: 10.5, color: c.muted)),
                ]),
                const SizedBox(height: 12),
                BarsChart(last7, height: 90, highlightLast: true),
              ]),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CardBox(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Monthly cups', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
                  Text('$ytd YTD', style: TextStyle(fontSize: 10.5, color: c.muted)),
                ]),
                const SizedBox(height: 12),
                BarsChart(monthCups, height: 90, highlightLast: true),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Most brewed beans', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('$homeCups home brews', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 12),
            for (final b in beansTop)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(children: [
                  SizedBox(width: 118, child: Text(b.bean.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.espresso))),
                  const SizedBox(width: 10),
                  Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(999), child: LinearProgressIndicator(value: b.count / maxBean, minHeight: 8, backgroundColor: c.surfaceMuted, valueColor: AlwaysStoppedAnimation(c.primary)))),
                  const SizedBox(width: 10),
                  SizedBox(width: 30, child: Text('${b.count}×', textAlign: TextAlign.right, style: TextStyle(fontFamily: kUi, fontSize: 12, fontWeight: FontWeight.w600, color: c.espresso))),
                ]),
              ),
            if (beansTop.isEmpty) Text('No brews this month.', style: TextStyle(fontSize: 11, color: c.muted)),
          ]),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Favorite brewing methods', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('$homeCups brews', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 12),
            StackBar([for (var i = 0; i < methods.length; i++) (label: methods[i].name, value: methods[i].count.toDouble(), color: methodColors[i % methodColors.length])]),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 6, children: [
              for (var i = 0; i < methods.length; i++)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: methodColors[i % methodColors.length], borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 5),
                  Text('${methods[i].name} ', style: TextStyle(fontSize: 11.5, color: c.espresso)),
                  Text('${methods[i].count}', style: TextStyle(fontFamily: kUi, fontSize: 11.5, fontWeight: FontWeight.w600, color: c.espresso)),
                ]),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Most visited cafés', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('$cafeCups cups · ${rp(sum.cafeCost)}', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 12),
            for (var i = 0; i < cafes.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(children: [
                  Container(width: 26, height: 26, alignment: Alignment.center, decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(999)), child: Text('${i + 1}', style: TextStyle(fontFamily: kUi, fontSize: 11.5, fontWeight: FontWeight.w600, color: c.espresso))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(cafes[i].name, style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
                      Text('${cafes[i].cups} cup${cafes[i].cups > 1 ? 's' : ''}', style: TextStyle(fontSize: 11, color: c.muted)),
                    ]),
                  ),
                  Text(rp(cafes[i].cost), style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
                ]),
              ),
            if (cafes.isEmpty) Text('No café visits this month.', style: TextStyle(fontSize: 11, color: c.muted)),
          ]),
        ),
      ]),
    );
  }

  Widget _stat(String label, String value, {bool green = false, bool smallLabel = false}) {
    final c = context.c;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontFamily: kUi, fontSize: smallLabel ? 8.5 : 9, fontWeight: FontWeight.w600, letterSpacing: 1.05, color: c.muted)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: green ? c.primary : c.espresso)),
      ]),
    );
  }
}
