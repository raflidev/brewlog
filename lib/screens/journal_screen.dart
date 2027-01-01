import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/charts.dart';
import 'shell.dart';

const kTabs = ['Timeline', 'Photo grid', 'Stickers', 'Carousel', 'Calendar'];
const kFilters = ['All Coffee', 'Home Brew', 'Café', 'Favorites'];

class JournalScreen extends StatefulWidget {
  final String initialTab;
  final String? day;
  const JournalScreen({super.key, this.initialTab = 'Timeline', this.day});
  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  late String tab;
  String filter = 'All Coffee';
  final Set<String> expanded = {};
  DateTime calMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  String? calDay;
  bool searchOpen = false;
  String query = '';
  final TextEditingController searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    tab = kTabs.contains(widget.initialTab) ? widget.initialTab : 'Timeline';
    if (widget.day != null) expanded.add(widget.day!);
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  List<Entry> get filtered {
    final store = StoreScope.read(context);
    return store.entries.where((e) {
      if (filter == 'Home Brew' && e.kind != 'brew') return false;
      if (filter == 'Café' && e.kind != 'cafe') return false;
      if (filter == 'Favorites' && !e.favorite) return false;
      final q = query.trim().toLowerCase();
      if (q.isNotEmpty) {
        final beanName = e.beanId == null ? '' : (store.beans.where((b) => b.id == e.beanId).firstOrNull?.name ?? '');
        if (!'${e.title} ${e.cafe} $beanName'.toLowerCase().contains(q)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
  }

  @override
  Widget build(BuildContext context) {
    final list = filtered;

    return ScreenScaffold(
      bottom: FloatingNav(index: 3, onAdd: () => openQuickAdd(context)),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Eyebrow('YOUR COFFEE DAYS', green: true),
              const SizedBox(height: 6),
              Text('Journal', style: Theme.of(context).textTheme.displayLarge),
            ]),
          ),
          RoundIconButton(icon: Icons.search_rounded, label: 'Search', onTap: () => setState(() => searchOpen = !searchOpen)),
        ]),
        if (searchOpen) ...[
          const SizedBox(height: 12),
          AppTextField(controller: searchCtrl, hint: 'Search coffee, café or bean', onChanged: (v) => setState(() => query = v)),
        ],
        const SizedBox(height: 16),
        Segmented(options: kTabs, value: tab, expand: false, pad: 8, fontSize: 11.5, onChanged: (v) => setState(() => tab = v)),
        const SizedBox(height: 12),
        if (tab == 'Timeline') ..._timeline(context, list),
        if (tab == 'Photo grid') ..._photoGrid(context, list),
        if (tab == 'Stickers') ..._stickers(context),
        if (tab == 'Carousel') ..._carousel(context, list),
        if (tab == 'Calendar') ..._calendar(context, list),
      ]),
    );
  }

  // ── Timeline ──────────────────────────────────────────────
  List<Widget> _timeline(BuildContext context, List<Entry> list) {
    final c = context.c;
    final store = StoreScope.read(context);
    final groups = <String, List<Entry>>{};
    for (final e in list) {
      groups.putIfAbsent(dayKey(e.at), () => []).add(e);
    }
    final keys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [for (final f in kFilters) Padding(padding: const EdgeInsets.only(right: 8), child: ChipPill(f, selected: filter == f, onTap: () => setState(() => filter = f)))]),
      ),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('‹ Swipe to favorite or delete', style: TextStyle(fontSize: 11, color: c.muted)),
        Text('${list.length} shown', style: TextStyle(fontSize: 11, color: c.muted)),
      ]),
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 28),
          child: CardBox(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            child: Column(children: [
              Icon(Icons.coffee_outlined, size: 28, color: c.muted),
              const SizedBox(height: 10),
              Text('Nothing here yet', style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
              const SizedBox(height: 4),
              Text(filter == 'Favorites' ? 'Swipe an entry to add it to Favorites.' : 'Log a brew or a café from the + button.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: c.muted)),
            ]),
          ),
        ),
      for (final k in keys) ...[
        const SizedBox(height: 16),
        Row(children: [
          Text(relativeDayLabel(groups[k]!.first.at), style: TextStyle(fontFamily: kUi, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: c.espresso)),
          if (relativeDayLabel(groups[k]!.first.at) != dayEyebrow(groups[k]!.first.at)) ...[
            const SizedBox(width: 8),
            Eyebrow(dayEyebrow(groups[k]!.first.at)),
          ],
        ]),
        const SizedBox(height: 8),
        ..._groupEntries(context, k, groups[k]!, store),
      ],
    ];
  }

  List<Widget> _groupEntries(BuildContext context, String key, List<Entry> all, AppStore store) {
    final c = context.c;
    final isToday = relativeDayLabel(all.first.at) == 'TODAY';
    final open = expanded.contains(key);
    final visible = isToday && !open && all.length > 2 ? all.sublist(0, 2) : all;
    final hidden = all.sublist(visible.length);
    final hiddenTotal = hidden.fold<double>(0, (s, e) => s + e.price);
    return [
      for (final e in visible)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Dismissible(
            key: ValueKey(e.id),
            background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(18)), child: Icon(Icons.star_rounded, color: c.primary)),
            secondaryBackground: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), decoration: BoxDecoration(color: c.dangerSoft, borderRadius: BorderRadius.circular(18)), child: Icon(Icons.delete_outline_rounded, color: c.danger)),
            confirmDismiss: (dir) async {
              if (dir == DismissDirection.startToEnd) {
                store.toggleFavorite(e.id);
                return false;
              }
              store.deleteEntry(e.id);
              final messenger = ScaffoldMessenger.of(context);
              messenger.hideCurrentSnackBar();
              messenger.showSnackBar(SnackBar(
                content: const Text('Entry deleted'),
                behavior: SnackBarBehavior.floating,
                action: SnackBarAction(label: 'Undo', onPressed: () => store.restoreEntry(e)),
              ));
              return true;
            },
            child: EntryRow(entry: e, onTap: () => openEntry(context, e)),
          ),
        ),
      if (hidden.isNotEmpty)
        Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: CardBox(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => setState(() => expanded.add(key)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${hidden.length} more ${hidden.length == 1 ? 'entry' : 'entries'} today', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.primary)),
              Row(children: [
                Text(rp(hiddenTotal), style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 16, color: c.muted),
              ]),
            ]),
          ),
        ),
    ];
  }

  // ── Photo grid ────────────────────────────────────────────
  List<Widget> _photoGrid(BuildContext context, List<Entry> list) {
    final c = context.c;
    final now = DateTime.now();
    return [
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Eyebrow('${kMonthsLong[now.month - 1].toUpperCase()} ${now.year} · ${list.length} MOMENTS'),
        Text('Newest first', style: TextStyle(fontSize: 11, color: c.muted)),
      ]),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length > 30 ? 30 : list.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1 / 1.12),
        itemBuilder: (ctx, i) {
          final e = list[i];
          return GestureDetector(
            onTap: () => openEntry(context, e),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(fit: StackFit.expand, children: [
                NetworkOrAssetImage(e.image),
                DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, const Color(0xDD08100B)], stops: const [0.3, 1]))),
                Positioned(top: 10, left: 10, child: Pill(e.kind == 'brew' ? 'HOME BREW' : 'CAFÉ', tone: PillTone.glass, fontSize: 9)),
                Positioned(top: 10, right: 10, child: Pill(e.rating.toStringAsFixed(1), tone: PillTone.glass, fontSize: 10, leading: const Icon(Icons.star_rounded, size: 10, color: Color(0xFF8A6A1F)))),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                    Text(rp(e.price), style: const TextStyle(fontFamily: kUi, fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                    Text('${e.kind == 'brew' ? e.method : e.cafe} · ${shortDay(e.at)} · ${timeLabel(e.at)}', style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: 0.8))),
                  ]),
                ),
              ]),
            ),
          );
        },
      ),
    ];
  }

  // ── Stickers ──────────────────────────────────────────────
  int page = 0;

  List<(String, String, String, List<String>)> _stickerPages(AppStore store) {
    String dd(DateTime t) => '${pad2(t.day)}.${pad2(t.month)}.${t.year.toString().substring(2)}';
    final out = <(String, String, String, List<String>)>[];
    final brews = store.entries.where((e) => e.kind == 'brew').toList();
    final cafes = store.entries.where((e) => e.kind == 'cafe').toList();
    if (brews.isNotEmpty) {
      final e = brews.first;
      out.add(('slow morning', '${dd(e.at)} · at home', '', [e.image, 'assets/img/cafe.jpg']));
    }
    if (cafes.isNotEmpty) {
      final e = cafes.first;
      final cafe = e.cafe ?? 'Café';
      out.add(('afternoon at ${cafe.split(' ').first}', '${dd(e.at)} · $cafe', rp(e.price), [e.image, 'assets/img/iced-latte.jpg']));
    }
    if (store.entries.isNotEmpty) {
      final first = store.entries.first;
      final sameDay = store.entries.where((x) => dayKey(x.at) == dayKey(first.at)).toList();
      final total = sameDay.fold<double>(0, (s, x) => s + x.price);
      out.add(('${sameDay.length} entries, one day', '${dd(first.at)} · ${sameDay.length} logged', rp(total), [first.image, 'assets/img/brew-gayo.jpg', 'assets/img/americano.jpg']));
    }
    return out;
  }

  List<Widget> _stickers(BuildContext context) {
    final c = context.c;
    final pages = _stickerPages(StoreScope.of(context));
    if (pages.isEmpty) return [const SizedBox(height: 24), Text('No stickers yet.', style: TextStyle(fontSize: 12, color: c.muted))];
    final p = pages[page % pages.length];
    return [
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Eyebrow('STICKER PAGES · ${pages.length} SAVED'),
        Text('Swipe pages', style: TextStyle(fontSize: 11, color: c.muted)),
      ]),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        height: 300,
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
        decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(22)),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.$1, style: TextStyle(fontFamily: kDisplay, fontSize: 32, height: 1.05, color: c.espresso)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(p.$2, style: TextStyle(fontSize: 11, color: c.muted)),
              Text(p.$3, style: TextStyle(fontFamily: kUi, fontSize: 12, fontWeight: FontWeight.w600, color: c.espresso)),
            ]),
            const Spacer(),
            Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 10, top: 30, child: Transform.rotate(angle: -0.12, child: _sticker(p.$4[0], 120, square: true))),
              if (p.$4.length > 1) Positioned(left: 120, top: 10, child: Transform.rotate(angle: 0.1, child: _sticker(p.$4[1], 130, square: false))),
            ]),
          ]),
          Positioned(top: 0, right: 0, child: Pill('AUTO STICKER', tone: PillTone.glass, fontSize: 9)),
        ]),
      ),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${pad2(page + 1)} / ${pad2(pages.length)}', style: TextStyle(fontSize: 11, color: c.muted)),
        Row(children: [
          RoundIconButton(icon: Icons.chevron_left_rounded, size: 34, label: 'Previous page', onTap: () => setState(() => page = (page + pages.length - 1) % pages.length)),
          const SizedBox(width: 8),
          RoundIconButton(icon: Icons.chevron_right_rounded, size: 34, label: 'Next page', onTap: () => setState(() => page = (page + 1) % pages.length)),
        ]),
      ]),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Sticker tray', style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
        Text('Drag a sticker onto a page', style: TextStyle(fontSize: 11, color: c.muted)),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 58,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final s in ['assets/img/cup.jpg', 'assets/img/iced-latte.jpg', 'assets/img/cafe.jpg', 'assets/img/brew-gayo.jpg', 'assets/img/kopi-susu.jpg', 'assets/img/americano.jpg'])
            Padding(padding: const EdgeInsets.only(right: 10), child: ClipOval(child: Image.asset(s, width: 58, height: 58, fit: BoxFit.cover))),
        ]),
      ),
    ];
  }

  Widget _sticker(String src, double size, {required bool square}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(square ? 16 : 999),
          border: Border.all(color: const Color(0xFFFFFDF9), width: 5),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 8))],
          image: DecorationImage(image: AssetImage(src), fit: BoxFit.cover),
        ),
      );

  // ── Carousel ──────────────────────────────────────────────
  List<Widget> _carousel(BuildContext context, List<Entry> list) {
    final c = context.c;
    return [
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Eyebrow('YOUR COFFEE CARDS'),
        Text('${list.length} entries', style: TextStyle(fontSize: 11, color: c.muted)),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 300,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: list.length > 20 ? 20 : list.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (ctx, i) {
            final e = list[i];
            return GestureDetector(
              onTap: () => openEntry(context, e),
              child: Container(
                width: 250,
                decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: c.border)),
                clipBehavior: Clip.antiAlias,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    height: 190,
                    child: Stack(fit: StackFit.expand, children: [
                      NetworkOrAssetImage(e.image),
                      Positioned(top: 12, right: 12, child: Pill(rp(e.price), tone: PillTone.glass)),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Eyebrow(e.kind == 'brew' ? 'HOME BREW' : 'CAFÉ', green: e.kind == 'brew'),
                      const SizedBox(height: 3),
                      Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kUi, fontSize: 16, fontWeight: FontWeight.w600, color: c.espresso)),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('${shortDay(e.at)} · ${timeLabel(e.at)}', style: TextStyle(fontSize: 11, color: c.muted)),
                        Stars(e.rating),
                      ]),
                    ]),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
    ];
  }

  // ── Calendar ──────────────────────────────────────────────
  List<Widget> _calendar(BuildContext context, List<Entry> list) {
    final c = context.c;
    final store = StoreScope.read(context);
    final dmap = dayMap(store.entries);
    final first = DateTime(calMonth.year, calMonth.month, 1).weekday % 7; // Sunday-first
    final daysInMonth = DateTime(calMonth.year, calMonth.month + 1, 0).day;
    final sel = calDay;
    final selList = sel == null ? <Entry>[] : ((dmap[sel] ?? <Entry>[]).toList()..sort((a, b) => a.at.compareTo(b.at)));
    return [
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${kMonthsLong[calMonth.month - 1]} ${calMonth.year}', style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
        Row(children: [
          RoundIconButton(icon: Icons.chevron_left_rounded, size: 32, label: 'Previous month', onTap: () => setState(() => calMonth = DateTime(calMonth.year, calMonth.month - 1, 1))),
          const SizedBox(width: 8),
          RoundIconButton(icon: Icons.chevron_right_rounded, size: 32, label: 'Next month', onTap: () => setState(() => calMonth = DateTime(calMonth.year, calMonth.month + 1, 1))),
        ]),
      ]),
      const SizedBox(height: 12),
      CardBox(
        child: Column(children: [
          Row(children: [for (final d in ['S', 'M', 'T', 'W', 'T', 'F', 'S']) Expanded(child: Center(child: Text(d, style: TextStyle(fontSize: 11, color: c.muted))))]),
          const SizedBox(height: 6),
          for (var w = 0; w < ((first + daysInMonth) / 7).ceil(); w++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Builder(builder: (ctx) {
                      final idx = w * 7 + d - first + 1;
                      if (idx < 1 || idx > daysInMonth) return const SizedBox(height: 36);
                      final key = '${calMonth.year}-${pad2(calMonth.month)}-${pad2(idx)}';
                      final cups = cupsOf(dmap[key] ?? const []);
                      final isSel = sel == key;
                      return Padding(
                        padding: const EdgeInsets.all(2),
                        child: GestureDetector(
                          onTap: () => setState(() => calDay = key),
                          child: Container(
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSel ? c.primary : (cups > 0 ? heatColor(c, cups) : Colors.transparent),
                              borderRadius: BorderRadius.circular(12),
                              border: cups == 0 ? Border.all(color: c.border) : null,
                            ),
                            child: Text('$idx', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: isSel ? c.onPrimary : c.espresso)),
                          ),
                        ),
                      );
                    }),
                  ),
              ]),
            ),
        ]),
      ),
      if (sel != null) ...[
        const SizedBox(height: 12),
        if (selList.isEmpty) Text('No entries on this day.', style: TextStyle(fontSize: 11, color: c.muted)),
        for (final e in selList) Padding(padding: const EdgeInsets.only(bottom: 8), child: EntryRow(entry: e, onTap: () => openEntry(context, e))),
      ],
    ];
  }
}
