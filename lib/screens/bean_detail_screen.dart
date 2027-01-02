import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/delete_item.dart';
import 'shell.dart';
import 'log_brew_screen.dart';

class BeanDetailScreen extends StatelessWidget {
  final String beanId;
  const BeanDetailScreen({super.key, required this.beanId});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = context.c;
    final bean = store.beans.where((b) => b.id == beanId).firstOrNull;
    if (bean == null) {
      return const ScreenScaffold(header: TopBar(title: 'Bean details'), content: Text('Bean not found.'));
    }
    return ScreenScaffold(
      bottomPad: 150,
      header: TopBar(
        title: 'Bean details',
        trailing: Pill('${bean.archived ? 'Archived' : 'Active'} · ${bean.remainingG.round()} g left', tone: PillTone.green),
      ),
      bottom: Container(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 18 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.bg.withValues(alpha: 0), c.bg])),
        child: Btn(label: 'Log a brew with this bean', block: true, onTap: () => openLogBrew(context, bean.id)),
      ),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        Text(bean.name, style: Theme.of(context).textTheme.displayMedium),
        const SizedBox(height: 6),
        Text('${bean.roastery} · ${bean.origin}', style: TextStyle(fontSize: 13.5, color: c.muted)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (bean.rating != null) Pill('${bean.rating!.toStringAsFixed(1)}', tone: PillTone.green, leading: Icon(Icons.star_rounded, size: 12, color: c.primary)),
          Pill('${bean.roast} roast'),
          Pill('${bean.process} process'),
          Pill('${bean.doseG} g / cup'),
        ]),
        const SizedBox(height: 16),
        ClipRRect(borderRadius: BorderRadius.circular(22), child: NetworkOrAssetImage(bean.image, width: double.infinity, height: 200)),
        const SizedBox(height: 16),
        CardBox(
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Remaining stock', style: TextStyle(fontSize: 11.5, color: c.muted)),
              Text('${bean.remainingG.round()} g of ${bean.weightG} g', style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(borderRadius: BorderRadius.circular(999), child: LinearProgressIndicator(value: bean.remainingPct, minHeight: 7, backgroundColor: c.surfaceMuted, valueColor: AlwaysStoppedAnimation(c.primary))),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('${bean.cupsLeft} cups left', style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('${(bean.remainingPct * 100).round()}% remaining · est. ${bean.doseG} g per cup', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _stat(context, 'COST / GRAM', rp(bean.costPerGram))),
          const SizedBox(width: 10),
          Expanded(child: _stat(context, 'COST / CUP', rp(bean.costPerCup))),
          const SizedBox(width: 10),
          Expanded(child: _stat(context, 'SERVINGS', '${bean.weightG ~/ bean.doseG} cups')),
        ]),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: _kv(context, 'PURCHASED', dateLabelIso(bean.purchased))),
              Expanded(child: _kv(context, 'ROASTED', dateLabelIso(bean.roasted))),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _kv(context, 'PURCHASE PRICE', rp(bean.price))),
              Expanded(child: _kv(context, 'ORIGINAL WEIGHT', '${bean.weightG} g')),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _kv(context, 'PROCESSING', bean.process)),
              Expanded(child: _kv(context, 'ROAST LEVEL', bean.roast)),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _kv(context, 'DEFAULT DOSE', '${bean.doseG} g')),
              Expanded(child: _kv(context, 'REMAINING WEIGHT', '${bean.remainingG.round()} g')),
            ]),
            const SizedBox(height: 16),
            Divider(color: c.border, height: 1),
            const SizedBox(height: 14),
            const Eyebrow('TASTING NOTES'),
            const SizedBox(height: 6),
            Text(bean.notes, style: TextStyle(fontSize: 13.5, color: c.espresso)),
          ]),
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 10, runSpacing: 8, children: [
          Btn(label: bean.archived ? 'Restore to shelf' : 'Archive', kind: 'ghost', small: true, onTap: () => store.updateBean(bean.id, (b) => b.archived = !b.archived)),
          Btn(label: 'Refill stock', kind: 'ghost', small: true, onTap: () => store.updateBean(bean.id, (b) => b.remainingG = b.weightG.toDouble())),
          DeleteItemButton(
            label: 'Delete bean',
            small: true,
            title: 'Delete ${bean.name}?',
            message: 'Removes this bag from your shelf and backups. Brew entries in your journal stay.',
            onDelete: () => _deleteBean(context, store, bean),
          ),
        ]),
      ]),
    );
  }

  void _deleteBean(BuildContext context, AppStore store, Bean bean) {
    final copy = Bean.fromJson(bean.toJson());
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop();
    store.deleteBean(bean.id);
    messenger?.showSnackBar(SnackBar(
      content: const Text('Bean deleted'),
      behavior: SnackBarBehavior.floating,
      action: SnackBarAction(label: 'Undo', onPressed: () => store.restoreBean(copy)),
    ));
  }

  Widget _stat(BuildContext context, String label, String value) {
    final c = context.c;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontFamily: kUi, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 1.05, color: c.muted)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
      ]),
    );
  }

  Widget _kv(BuildContext context, String label, String value) {
    final c = context.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: c.muted)),
      const SizedBox(height: 3),
      Text(value, style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
    ]);
  }
}
