import 'models.dart';

const kMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const kMonthsLong = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const kDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String rp(num n) {
  final s = n.round().abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}Rp$buf';
}

String pad2(int n) => n.toString().padLeft(2, '0');

String dayEyebrow(DateTime d) => '${kDays[d.weekday - 1].toUpperCase()} · ${pad2(d.day)} ${kMonths[d.month - 1].toUpperCase()} ${d.year}';

String shortDay(DateTime d) => '${d.day} ${kMonths[d.month - 1]}';

String dateLabel(DateTime d) => '${pad2(d.day)} ${kMonths[d.month - 1]} ${d.year}';

String dateLabelIso(String iso) => dateLabel(DateTime.parse(iso));

String timeLabel(DateTime d) => '${pad2(d.hour)}:${pad2(d.minute)}';

String dayKey(DateTime d) => '${d.year}-${pad2(d.month)}-${pad2(d.day)}';

String relativeDayLabel(DateTime d, [DateTime? nowIn]) {
  final now = nowIn ?? DateTime.now();
  final a = DateTime(d.year, d.month, d.day);
  final b = DateTime(now.year, now.month, now.day);
  final diff = b.difference(a).inDays;
  if (diff == 0) return 'TODAY';
  if (diff == 1) return 'YESTERDAY';
  return dayEyebrow(d);
}

String greeting(DateTime now) {
  final h = now.hour;
  if (h < 11) return 'Good morning';
  if (h < 15) return 'Good afternoon';
  if (h < 19) return 'Good evening';
  return 'Good night';
}

String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// ───────────────────────── stats ─────────────────────────

Map<String, List<Entry>> dayMap(List<Entry> entries) {
  final m = <String, List<Entry>>{};
  for (final e in entries) {
    m.putIfAbsent(dayKey(e.at), () => []).add(e);
  }
  return m;
}

int cupsOf(List<Entry> list) => list.fold(0, (n, e) => n + e.cups);

List<Entry> monthEntries(List<Entry> entries, int y, int m) => entries.where((e) => e.at.year == y && e.at.month == m).toList();

class MonthSummary {
  final List<Entry> list, home, cafe;
  final double homeCost, cafeCost, total;
  final int cups, beansUsed;
  MonthSummary(this.list, this.home, this.cafe, this.homeCost, this.cafeCost, this.total, this.cups, this.beansUsed);
  double get avgPerCup => cups > 0 ? total / cups : 0;
  int get cafeCups => cafe.fold(0, (n, e) => n + e.cups);
}

MonthSummary monthSummary(List<Entry> entries, int y, int m) {
  final list = monthEntries(entries, y, m);
  final home = list.where((e) => e.kind == 'brew').toList();
  final cafe = list.where((e) => e.kind == 'cafe').toList();
  final homeCost = home.fold<double>(0, (s, e) => s + e.price);
  final cafeCost = cafe.fold<double>(0, (s, e) => s + e.price);
  final cups = home.length + cafe.fold<int>(0, (n, e) => n + e.cups);
  final dose = home.fold<int>(0, (s, e) => s + (e.doseG ?? 0));
  return MonthSummary(list, home, cafe, homeCost, cafeCost, homeCost + cafeCost, cups, dose);
}

class Streaks {
  final int current, longest;
  Streaks(this.current, this.longest);
}

Streaks streaksOf(List<Entry> entries, [DateTime? nowIn]) {
  final now = nowIn ?? DateTime.now();
  final keys = dayMap(entries).keys.toList()..sort();
  var longest = 0, run = 0;
  DateTime? prev;
  for (final k in keys) {
    final d = DateTime.parse(k);
    if (prev != null && d.difference(prev).inDays == 1) {
      run += 1;
    } else {
      run = 1;
    }
    if (run > longest) longest = run;
    prev = d;
  }
  var cur = 0;
  var cursor = DateTime(now.year, now.month, now.day);
  final m = dayMap(entries);
  if (!m.containsKey(dayKey(cursor))) cursor = cursor.subtract(const Duration(days: 1));
  while (m.containsKey(dayKey(cursor))) {
    cur += 1;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return Streaks(cur, longest);
}

class DayCups {
  final DateTime date;
  final String key;
  final int cups;
  DayCups(this.date, this.key, this.cups);
}

List<DayCups> lastNDays(List<Entry> entries, int days, [DateTime? endIn]) {
  final end = endIn ?? DateTime.now();
  final m = dayMap(entries);
  final start = DateTime(end.year, end.month, end.day).subtract(Duration(days: days - 1));
  final out = <DayCups>[];
  for (var i = 0; i < days; i++) {
    final d = start.add(Duration(days: i));
    final k = dayKey(d);
    out.add(DayCups(d, k, cupsOf(m[k] ?? const [])));
  }
  return out;
}

class MonthTotal {
  final int y, m, cups;
  final String label;
  final double total;
  MonthTotal(this.y, this.m, this.label, this.total, this.cups);
}

List<MonthTotal> monthTotals(List<Entry> entries, int monthsBack, [DateTime? nowIn]) {
  final now = nowIn ?? DateTime.now();
  final out = <MonthTotal>[];
  for (var i = monthsBack - 1; i >= 0; i--) {
    final d = DateTime(now.year, now.month - i, 1);
    final s = monthSummary(entries, d.year, d.month);
    out.add(MonthTotal(d.year, d.month, kMonths[d.month - 1], s.total, s.cups));
  }
  return out;
}

int yearCups(List<Entry> entries, int year) => entries.where((e) => e.at.year == year).fold(0, (n, e) => n + e.cups);

List<({Bean bean, int count})> topBeans(List<Entry> entries, int y, int m, List<Bean> beans) {
  final counts = <String, int>{};
  for (final e in monthEntries(entries, y, m)) {
    if (e.kind != 'brew' || e.beanId == null) continue;
    counts[e.beanId!] = (counts[e.beanId!] ?? 0) + 1;
  }
  final out = <({Bean bean, int count})>[];
  counts.forEach((id, n) {
    final b = beans.where((x) => x.id == id).toList();
    if (b.isNotEmpty) out.add((bean: b.first, count: n));
  });
  out.sort((a, b) => b.count.compareTo(a.count));
  return out;
}

List<({String name, int count})> topMethods(List<Entry> entries, int y, int m) {
  final counts = <String, int>{};
  for (final e in monthEntries(entries, y, m)) {
    if (e.kind != 'brew' || e.method == null) continue;
    counts[e.method!] = (counts[e.method!] ?? 0) + 1;
  }
  final out = counts.entries.map((e) => (name: e.key, count: e.value)).toList();
  out.sort((a, b) => b.count.compareTo(a.count));
  return out;
}

List<({String name, int cups, double cost})> topCafes(List<Entry> entries, int y, int m) {
  final map = <String, ({int cups, double cost})>{};
  for (final e in monthEntries(entries, y, m)) {
    if (e.kind != 'cafe' || e.cafe == null) continue;
    final c = map[e.cafe!] ?? (cups: 0, cost: 0.0);
    map[e.cafe!] = (cups: c.cups + e.cups, cost: c.cost + e.price);
  }
  final out = map.entries.map((e) => (name: e.key, cups: e.value.cups, cost: e.value.cost)).toList();
  out.sort((a, b) => b.cost.compareTo(a.cost));
  return out;
}

String cupsText(int n) => n == 1 ? '1 cup' : '$n cups';
