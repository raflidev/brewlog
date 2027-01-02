import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';
import 'bean_detail_screen.dart';
import 'add_bean_screen.dart';

class BeansScreen extends StatefulWidget {
  const BeansScreen({super.key});
  @override
  State<BeansScreen> createState() => _BeansScreenState();
}

class _BeansScreenState extends State<BeansScreen> {
  String tab = 'active';
  int sortIdx = 0;
  bool searchOpen = false;
  String query = '';
  final TextEditingController searchCtrl = TextEditingController();
  static const sorts = ['Newest first', 'Oldest first', 'Name A–Z'];

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = context.c;
    final active = store.beans.where((b) => !b.archived).toList();
    final archived = store.beans.where((b) => b.archived).toList();
    var list = [...(tab == 'active' ? active : archived)];
    if (sortIdx == 1) list = list.reversed.toList();
    if (sortIdx == 2) list.sort((a, b) => a.name.compareTo(b.name));
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) list = list.where((b) => '${b.name} ${b.roastery} ${b.origin}'.toLowerCase().contains(q)).toList();
    final favs = store.favoritesOrder.map((id) => store.beans.where((b) => b.id == id).firstOrNull).whereType<Bean>().toList();

    return ScreenScaffold(
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Eyebrow('YOUR SHELF · ${active.length} ACTIVE', green: true),
                const SizedBox(height: 6),
                Text('Your beans', style: Theme.of(context).textTheme.displayLarge),
              ]),
            ),
            Row(children: [
              RoundIconButton(icon: Icons.search_rounded, label: 'Search beans', onTap: () => setState(() => searchOpen = !searchOpen)),
              const SizedBox(width: 8),
              RoundIconButton(icon: Icons.add_rounded, solid: true, label: 'Add coffee beans', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddBeanScreen()))),
            ]),
          ]),
          if (searchOpen) ...[
            const SizedBox(height: 12),
            AppTextField(controller: searchCtrl, hint: 'Search beans, roastery or origin', onChanged: (v) => setState(() => query = v)),
          ],
          const SizedBox(height: 16),
          Row(children: [
            SizedBox(
              width: 190,
              child: Segmented(options: ['Active ${active.length}', 'Archived ${archived.length}'], value: tab == 'active' ? 'Active ${active.length}' : 'Archived ${archived.length}', onChanged: (v) => setState(() => tab = v.startsWith('Active') ? 'active' : 'archived')),
            ),
            const Spacer(),
            InkWell(
              onTap: () => setState(() => sortIdx = (sortIdx + 1) % sorts.length),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(999)),
                child: Row(children: [
                  Text(sorts[sortIdx], style: TextStyle(fontFamily: kUi, fontSize: 12, fontWeight: FontWeight.w600, color: c.espresso)),
                  const SizedBox(width: 5),
                  Icon(Icons.swap_vert_rounded, size: 14, color: c.espresso),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: CardBox(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
                child: Column(children: [
                  Icon(Icons.coffee_outlined, size: 28, color: c.muted),
                  const SizedBox(height: 10),
                  Text(
                    tab == 'archived' ? 'No archived beans' : (q.isNotEmpty ? 'No beans match your search' : 'No beans yet'),
                    style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tab == 'archived' ? 'Beans you archive will show up here.' : 'Tap + to add your first bag of coffee beans.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: c.muted),
                  ),
                ]),
              ),
            ),
          for (final b in list) Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _FeaturedBean(bean: b, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BeanDetailScreen(beanId: b.id)))),
          ),
          if (tab == 'active' && favs.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Favorites order', style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('Hold & drag to reorder', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 10),
            SizedBox(
              height: 92,
              child: ReorderableListView.builder(
                scrollDirection: Axis.horizontal,
                buildDefaultDragHandles: false,
                itemCount: favs.length,
                onReorder: (oldIndex, newIndex) {
                  final ids = favs.map((b) => b.id).toList();
                  if (newIndex > oldIndex) newIndex -= 1;
                  final moved = ids.removeAt(oldIndex);
                  ids.insert(newIndex, moved);
                  store.reorderFavorites(ids);
                },
                itemBuilder: (ctx, i) {
                  final b = favs[i];
                  return ReorderableDelayedDragStartListener(
                    key: ValueKey(b.id),
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BeanDetailScreen(beanId: b.id))),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 74,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: i == 0 ? c.primarySoft : c.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: i == 0 ? c.primary : c.border),
                          ),
                          child: Column(children: [
                            NetworkOrAssetImage(b.image, width: 64, height: 54, radius: BorderRadius.circular(12)),
                            const SizedBox(height: 5),
                            Text(b.name.split(' ').first, style: TextStyle(fontFamily: kUi, fontSize: 10.5, fontWeight: FontWeight.w600, color: c.espresso)),
                          ]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeaturedBean extends StatelessWidget {
  final Bean bean;
  final VoidCallback onTap;
  const _FeaturedBean({required this.bean, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return CardBox(
      padding: EdgeInsets.zero,
      radius: 22,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
          onTap: onTap,
          child: SizedBox(
            height: 168,
            child: Stack(fit: StackFit.expand, children: [
              ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(22)), child: NetworkOrAssetImage(bean.image)),
              Positioned(
                left: 12,
                top: 12,
                child: Pill(bean.archived ? 'Archived' : 'Active', tone: PillTone.glass, leading: Icon(Icons.circle, size: 7, color: bean.archived ? c.muted : c.primary)),
              ),
              Positioned(top: 10, right: 10, child: RoundIconButton(icon: Icons.edit_outlined, size: 34, label: 'Open bean details', onTap: onTap)),
              Positioned(left: 12, bottom: 12, child: Pill('${rp(bean.costPerCup)} / brew', tone: PillTone.glass)),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(bean.name, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 3),
                  Text('${bean.roastery} · ${bean.origin}', style: TextStyle(fontSize: 11.5, color: c.muted)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${bean.remainingG.round()} g left', style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.primary)),
                Text('remaining', style: TextStyle(fontSize: 11, color: c.muted)),
              ]),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: [
              Pill('${bean.roast} roast'),
              Pill(bean.process),
              Pill('${bean.doseG} g / cup'),
            ]),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Remaining stock', style: TextStyle(fontSize: 11.5, color: c.muted)),
              Text('${bean.remainingG.round()} / ${bean.weightG} g', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: bean.remainingPct, minHeight: 5, backgroundColor: c.surfaceMuted, valueColor: AlwaysStoppedAnimation(c.primary)),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${bean.cupsLeft} cups left', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('Est. ${bean.doseG} g per cup', style: TextStyle(fontSize: 11.5, color: c.muted)),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _kv(context, 'PAID', rp(bean.price))),
              Expanded(child: _kv(context, 'COST / G', rp(bean.costPerGram))),
              Expanded(child: _kv(context, 'COST / CUP', rp(bean.costPerCup))),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _kv(context, 'PURCHASED', dateLabelIso(bean.purchased))),
              Expanded(child: _kv(context, 'ROASTED', dateLabelIso(bean.roasted))),
              Expanded(child: _kv(context, 'ORIGINAL', '${bean.weightG} g')),
            ]),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('NOTES', style: TextStyle(fontFamily: kUi, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 1.2, color: c.muted)),
              const SizedBox(width: 10),
              Expanded(child: Text(bean.notes, style: TextStyle(fontSize: 12.5, color: c.espresso))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _kv(BuildContext context, String label, String value) {
    final c = context.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: c.muted)),
      const SizedBox(height: 3),
      Text(value, style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
    ]);
  }
}
