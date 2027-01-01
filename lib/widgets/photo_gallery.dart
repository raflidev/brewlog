import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../photos.dart';
import '../theme.dart';
import 'common.dart';

/// Optional brew photo gallery, editable both while logging and after the
/// entry has been saved. Photos are compressed before they reach [onChanged].
class PhotoGalleryEditor extends StatefulWidget {
  final List<String> photos;
  final ValueChanged<List<String>> onChanged;
  final String emptyText;
  const PhotoGalleryEditor({super.key, required this.photos, required this.onChanged, required this.emptyText});

  @override
  State<PhotoGalleryEditor> createState() => _PhotoGalleryEditorState();
}

class _PhotoGalleryEditorState extends State<PhotoGalleryEditor> {
  bool busy = false;

  void _notice(String message) {
    if (!mounted) return;
    final m = ScaffoldMessenger.maybeOf(context);
    m?.hideCurrentSnackBar();
    m?.showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
  }

  Future<void> _add() async {
    if (busy) return;
    final remaining = kMaxPhotosPerEntry - widget.photos.length;
    if (remaining <= 0) {
      _notice('Up to $kMaxPhotosPerEntry photos per entry.');
      return;
    }
    setState(() => busy = true);
    try {
      final picked = await ImagePicker().pickMultiImage(maxWidth: 1280, maxHeight: 1280, imageQuality: 80, limit: remaining);
      if (picked.isEmpty || !mounted) return;
      final added = <String>[];
      for (final file in picked.take(remaining)) {
        String? data;
        try {
          data = photoDataFromBytes(await file.readAsBytes());
        } catch (_) {
          data = null;
        }
        if (data != null) added.add(data);
      }
      if (!mounted) return;
      if (added.isEmpty) {
        _notice('Those photos could not be read.');
      } else {
        widget.onChanged([...widget.photos, ...added]);
        if (picked.length > remaining) _notice('Up to $kMaxPhotosPerEntry photos per entry.');
      }
    } catch (_) {
      _notice('Could not open the photo picker.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (widget.photos.isEmpty) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.photo_library_outlined, size: 18, color: c.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(widget.emptyText, style: TextStyle(fontSize: 12, height: 1.35, color: c.muted))),
        ]),
        const SizedBox(height: 10),
        if (busy)
          Row(children: [
            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: c.primary)),
            const SizedBox(width: 8),
            Text('Adding photo…', style: TextStyle(fontSize: 12, color: c.muted)),
          ])
        else
          Btn(label: 'Add photos', icon: Icons.add_a_photo_outlined, kind: 'soft', small: true, onTap: _add),
      ]);
    }
    return Wrap(spacing: 10, runSpacing: 10, children: [
      for (var i = 0; i < widget.photos.length; i++) _thumb(context, i),
      if (busy) _busyTile(context) else if (widget.photos.length < kMaxPhotosPerEntry) _addTile(context),
    ]);
  }

  Widget _thumb(BuildContext context, int i) {
    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(fit: StackFit.expand, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Semantics(image: true, label: 'Photo ${i + 1}', child: NetworkOrAssetImage(widget.photos[i])),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: Semantics(
            button: true,
            label: 'Remove photo ${i + 1}',
            child: InkWell(
              onTap: () => widget.onChanged([...widget.photos]..removeAt(i)),
              customBorder: const CircleBorder(),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.58), shape: BoxShape.circle),
                child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _addTile(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      label: 'Add photos',
      child: InkWell(
        onTap: _add,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add_a_photo_outlined, size: 20, color: c.primary),
            const SizedBox(height: 5),
            Text('Add', style: TextStyle(fontFamily: kUi, fontSize: 11, fontWeight: FontWeight.w600, color: c.primary)),
          ]),
        ),
      ),
    );
  }

  Widget _busyTile(BuildContext context) {
    final c = context.c;
    return Container(
      width: 92,
      height: 92,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
      child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: c.primary)),
    );
  }
}
