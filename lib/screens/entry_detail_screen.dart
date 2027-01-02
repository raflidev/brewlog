import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/delete_item.dart';
import '../widgets/photo_gallery.dart';
import 'shell.dart';
import 'log_brew_screen.dart';
import 'log_cafe_screen.dart';
import 'sticker_studio_screen.dart';

class EntryDetailScreen extends StatelessWidget {
  final Entry entry;
  const EntryDetailScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = context.c;
    final e = store.entries.where((x) => x.id == entry.id).firstOrNull ?? entry;
    final bean = e.beanId != null ? store.beans.where((b) => b.id == e.beanId).firstOrNull : null;
    final suggestion = store.beans.where((b) => !b.archived && b.id != e.beanId).firstOrNull ?? store.beans.where((b) => !b.archived).firstOrNull;
    final chips = (e.notes ?? '').split(RegExp(r'[,·.]')).map((s) => s.trim()).where((s) => s.isNotEmpty).take(3).toList();

    return ScreenScaffold(
      bottomPad: 150,
      header: TopBar(
        title: e.kind == 'cafe' ? 'Café · ${e.cafe}' : 'Home brew · ${e.title}',
        trailing: Pill(rp(e.price), tone: PillTone.green),
      ),
      bottom: Container(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 18 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.bg.withValues(alpha: 0), c.bg])),
        child: Row(children: [
          Expanded(child: Btn(label: 'Favorite', kind: 'ghost', icon: e.favorite ? Icons.star_rounded : Icons.star_border_rounded, onTap: () => store.toggleFavorite(e.id))),
          const SizedBox(width: 10),
          Expanded(child: Btn(label: 'Log again', icon: Icons.refresh_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => e.kind == 'brew' ? LogBrewScreen(beanId: e.beanId) : const LogCafeScreen())))),
          const SizedBox(width: 10),
          DeleteItemButton(
            iconOnly: true,
            label: 'Delete entry',
            title: 'Delete ${e.title}?',
            message: 'Removes this ${e.kind == 'brew' ? 'brew' : 'café visit'} from your journal and backups.',
            onDelete: () => _deleteEntry(context, store, e),
          ),
        ]),
      ),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Eyebrow('${dayEyebrow(e.at)} · ${timeLabel(e.at)}'),
              const SizedBox(height: 8),
              Text(e.title, style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 4),
              Text(e.kind == 'cafe' ? '${e.cafe}${(e.location ?? '').isNotEmpty ? ' · ${e.location}' : ''}' : '${bean?.roastery ?? ''} · ${e.method ?? 'Brew'}', style: TextStyle(fontSize: 13.5, color: c.muted)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Row(children: [
              Icon(Icons.star_rounded, size: 18, color: c.star),
              const SizedBox(width: 3),
              Text(e.rating.toStringAsFixed(1), style: TextStyle(fontFamily: kUi, fontSize: 20, fontWeight: FontWeight.w700, color: c.espresso)),
              const SizedBox(width: 3),
              Text('/ 5', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 8),
            InkWell(onTap: () => store.toggleFavorite(e.id), child: Pill(e.favorite ? 'Favorited' : 'Favorite', tone: PillTone.green)),
          ]),
        ]),
        const SizedBox(height: 16),
        ClipRRect(borderRadius: BorderRadius.circular(22), child: NetworkOrAssetImage(e.cover, width: double.infinity, height: 250)),
        if (e.kind == 'brew') ...[
          const SizedBox(height: 12),
          CardBox(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Eyebrow('PHOTOS'),
                Text(e.photos.isEmpty ? 'Optional' : '${e.photos.length} photo${e.photos.length == 1 ? '' : 's'}', style: TextStyle(fontSize: 11, color: c.muted)),
              ]),
              const SizedBox(height: 10),
              PhotoGalleryEditor(
                photos: e.photos,
                onChanged: (v) => store.updateEntry(e.id, (x) => x.photos = v),
                emptyText: 'No photos yet — add one any time.',
              ),
            ]),
          ),
        ],
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _stat(context, 'PAID', rp(e.price))),
          const SizedBox(width: 10),
          Expanded(child: _stat(context, e.kind == 'cafe' ? 'QUANTITY' : 'DOSE', e.kind == 'cafe' ? '${e.qty ?? 1} cup${(e.qty ?? 1) > 1 ? 's' : ''}' : '${e.doseG ?? 0} g')),
          const SizedBox(width: 10),
          Expanded(child: _stat(context, e.kind == 'cafe' ? 'CAFÉ' : 'WATER', e.kind == 'cafe' ? (e.cafe ?? '—') : '${e.waterMl ?? 0} ml')),
        ]),
        if (e.kind == 'brew') ...[
          const SizedBox(height: 12),
          CardBox(
            child: Column(children: [
              Row(children: [
                Expanded(child: _kv(context, 'METHOD', e.method ?? '—')),
                Expanded(child: _kv(context, 'TEMP', '${e.tempC ?? 92}°C')),
                Expanded(child: _kv(context, 'RATIO', e.ratio ?? '1:16')),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _kv(context, 'GRIND', e.grind ?? 'Medium-fine')),
                Expanded(child: _kv(context, 'TIME', e.time ?? '2:30')),
                Expanded(child: _kv(context, 'BEAN', e.title)),
              ]),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Eyebrow('TASTING NOTES'),
              InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StickerStudioScreen(entry: e))), child: Text('Make sticker ↗', style: TextStyle(fontFamily: kUi, fontSize: 12, fontWeight: FontWeight.w600, color: c.primary))),
            ]),
            const SizedBox(height: 8),
            Text('“${e.notes ?? 'A quiet cup.'}”', style: TextStyle(fontFamily: kDisplay, fontSize: 21, height: 1.3, color: c.espresso)),
            if (chips.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [for (final ch in chips) Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(999)), child: Text(ch, style: TextStyle(fontSize: 11.5, color: c.espresso)))]),
            ],
            if (e.kind == 'cafe') ...[
              const SizedBox(height: 16),
              Row(children: [
                Icon(Icons.place_outlined, size: 16, color: c.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${e.cafe}, ${(e.location ?? '').split(',').first}', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
                    Text(e.location ?? '', style: TextStyle(fontSize: 11, color: c.muted)),
                  ]),
                ),
                const Pill('Map'),
              ]),
            ],
          ]),
        ),
        if (e.kind == 'cafe' && suggestion != null) ...[
          const SizedBox(height: 12),
          CardBox(
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Brew it at home', style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
                InkWell(onTap: () => openLogBrew(context, suggestion.id), child: Text('Try it ↗', style: TextStyle(fontFamily: kUi, fontSize: 12, fontWeight: FontWeight.w600, color: c.primary))),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                NetworkOrAssetImage(suggestion.image, width: 52, height: 52, radius: BorderRadius.circular(14)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(suggestion.name, style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
                    Text('${suggestion.name.split(' ').first} · V60 · ${suggestion.doseG} g', style: TextStyle(fontSize: 11.5, color: c.muted)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(rp(suggestion.costPerCup), style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
                  Text('you save ${rp(e.price - suggestion.costPerCup)}', style: TextStyle(fontSize: 11, color: c.muted)),
                ]),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  void _deleteEntry(BuildContext context, AppStore store, Entry e) {
    final copy = Entry.fromJson(e.toJson());
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).popUntil((r) => r.isFirst);
    store.deleteEntry(e.id);
    messenger?.showSnackBar(SnackBar(
      content: const Text('Entry deleted'),
      behavior: SnackBarBehavior.floating,
      action: SnackBarAction(label: 'Undo', onPressed: () => store.restoreEntry(copy)),
    ));
  }

  Widget _stat(BuildContext context, String label, String value) {
    final c = context.c;
    return CardBox(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontFamily: kUi, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 1.05, color: c.muted)),
        const SizedBox(height: 4),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
      ]),
    );
  }

  Widget _kv(BuildContext context, String label, String value) {
    final c = context.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: c.muted)),
      const SizedBox(height: 3),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
    ]);
  }
}
