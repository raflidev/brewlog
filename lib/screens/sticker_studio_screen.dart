import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class StickerStudioScreen extends StatefulWidget {
  final Entry entry;
  const StickerStudioScreen({super.key, required this.entry});
  @override
  State<StickerStudioScreen> createState() => _StickerStudioScreenState();
}

class _StickerStudioScreenState extends State<StickerStudioScreen> {
  bool crop = true;
  String aspect = '1:1';
  double zoom = 1.4;
  int colorIdx = 0;
  double size = 190, angle = 0;
  bool saved = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final e = widget.entry;
    final day = '${pad2(e.at.day)}.${pad2(e.at.month)}.${e.at.year.toString().substring(2)}';

    if (crop) {
      return Scaffold(
        backgroundColor: c.editorBg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(children: [
                  RoundIconButton(icon: Icons.arrow_back_rounded, label: 'Back', onTap: () => Navigator.pop(context)),
                  Expanded(child: Center(child: Text('Crop for sticker', style: TextStyle(fontFamily: kUi, fontSize: 14.5, fontWeight: FontWeight.w600, color: c.onDark)))),
                  InkWell(onTap: () => setState(() => zoom = 1.4), child: Text('Reset', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.onDark))),
                ]),
              ),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(999)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF9FD3A9), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('Cup detected · auto-crop ready', style: TextStyle(fontSize: 11.5, color: c.onDark)),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: aspect == 'Orig.' ? 4 / 3 : (aspect == '4:5' ? 4 / 5 : (aspect == '3:4' ? 3 / 4 : 1)),
                    child: Stack(fit: StackFit.expand, children: [
                      Transform.scale(scale: zoom, child: NetworkOrAssetImage(e.image)),
                      Positioned(left: 14, right: 14, top: 14, bottom: 14, child: Container(decoration: BoxDecoration(border: Border.all(color: Colors.white.withValues(alpha: 0.55)), borderRadius: BorderRadius.circular(8)))),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('ASPECT RATIO', style: TextStyle(fontFamily: kUi, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 1.3, color: Colors.white.withValues(alpha: 0.55))),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                for (final a in ['Orig.', '1:1', '4:5', '3:4'])
                  InkWell(
                    onTap: () => setState(() => aspect = a),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: aspect == a ? c.onDark : c.editorSurface, borderRadius: BorderRadius.circular(999), border: Border.all(color: c.editorBorder)),
                      child: Text(a, style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: aspect == a ? c.editorBg : c.onDark)),
                    ),
                  ),
              ]),
              const SizedBox(height: 8),
              Text('${aspect == 'Orig.' ? 'Original' : aspect} · Auto-framed around the cup', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0x299FD3A9), borderRadius: BorderRadius.circular(999)), child: const Text('Auto Cropped', style: TextStyle(fontFamily: kUi, fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF9FD3A9)))),
                Text('Cutout applied', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Text('Zoom', style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.6))),
                Expanded(child: Slider(value: zoom, min: 1, max: 2.4, activeColor: const Color(0xFF9FD3A9), onChanged: (v) => setState(() => zoom = v))),
                Text('${zoom.toStringAsFixed(1)}×', style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.onDark)),
              ]),
              const SizedBox(height: 8),
              Text('Auto crop + cutout included · fine-tune inside the frame', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.45))),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(child: Btn(label: 'Cancel', kind: 'ghost', onTap: () => Navigator.pop(context))),
                const SizedBox(width: 12),
                Expanded(child: Btn(label: 'Save & make sticker', onTap: () => setState(() => crop = false))),
              ]),
            ]),
          ),
        ),
      );
    }

    final cardColors = [
      (c.primarySoft, c.espresso, 'Sage'),
      (c.caramelSoft, c.espresso, 'Cream'),
      (c.caramel, const Color(0xFF2B1D10), 'Caramel'),
      (const Color(0xFF241D18), const Color(0xFFFBF8F2), 'Ink'),
    ];
    final card = cardColors[colorIdx];

    return ScreenScaffold(
      bottomPad: 150,
      header: TopBar(
        title: 'Sticker studio',
        trailing: InkWell(
          onTap: () => setState(() { size = 190; angle = 0; colorIdx = 0; }),
          child: Text('Reset', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
        ),
      ),
      bottom: Container(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 18 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.bg.withValues(alpha: 0), c.bg])),
        child: Row(children: [
          Expanded(child: Btn(label: 'Reset', kind: 'ghost', icon: Icons.refresh_rounded, onTap: () => setState(() { size = 190; angle = 0; }))),
          const SizedBox(width: 10),
          Expanded(child: Btn(label: 'Save composition', onTap: () => setState(() => saved = true))),
        ]),
      ),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
          decoration: BoxDecoration(color: card.$1, borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              Padding(
                padding: const EdgeInsets.only(right: 80),
                child: Text('slow morning', style: TextStyle(fontFamily: kDisplay, fontSize: 32, height: 1.05, color: card.$2)),
              ),
              Positioned(top: 0, right: 0, child: Pill('AUTO STICKER', tone: PillTone.glass, fontSize: 9)),
            ]),
            const SizedBox(height: 6),
            Text('$day · ${e.kind == 'cafe' ? e.cafe : 'at home'}', style: TextStyle(fontSize: 11, color: card.$2.withValues(alpha: 0.65))),
            const SizedBox(height: 10),
            SizedBox(
              height: 240,
              child: Stack(alignment: Alignment.center, children: [
                Positioned(
                  left: 6,
                  top: 40,
                  child: Transform.rotate(
                    angle: -0.12,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFFDF9), width: 5),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 18, offset: const Offset(0, 8))],
                        image: const DecorationImage(image: AssetImage('assets/img/cafe.jpg'), fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: angle * math.pi / 180,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFFFDF9), width: 6),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 12))],
                      image: DecorationImage(image: AssetImage(e.image), fit: BoxFit.cover),
                    ),
                  ),
                ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Card colour', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
          Text(card.$3, style: TextStyle(fontSize: 11, color: c.muted)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          for (var i = 0; i < cardColors.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => setState(() => colorIdx = i),
                child: Container(width: 44, height: 44, decoration: BoxDecoration(color: cardColors[i].$1, borderRadius: BorderRadius.circular(14), border: Border.all(color: i == colorIdx ? c.primary : c.border, width: i == colorIdx ? 2 : 1))),
              ),
            ),
        ]),
        const SizedBox(height: 16),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Layers', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('Auto cup + photo · 2 layers', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 8),
            Text('Cup and photo layers', style: TextStyle(fontSize: 11, color: c.muted)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                ClipOval(child: NetworkOrAssetImage(e.image, width: 34, height: 34)),
                const SizedBox(width: 10),
                Text('Cup sticker', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
              ]),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                NetworkOrAssetImage('assets/img/cafe.jpg', width: 34, height: 34, radius: BorderRadius.circular(10)),
                const SizedBox(width: 10),
                Text('Photo layer', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Size · ${size.round()} px', style: TextStyle(fontSize: 11, color: c.muted)),
          Text('Angle · ${angle.round()}°', style: TextStyle(fontSize: 11, color: c.muted)),
        ]),
        Row(children: [
          Expanded(child: Slider(value: size, min: 120, max: 260, activeColor: c.primary, onChanged: (v) => setState(() => size = v))),
          Expanded(child: Slider(value: angle, min: -30, max: 30, activeColor: c.primary, onChanged: (v) => setState(() => angle = v))),
        ]),
        Text('Auto cutout ready · drag, pinch or twist to fine-tune', style: TextStyle(fontSize: 11, color: c.muted)),
        if (saved) Padding(padding: const EdgeInsets.only(top: 12), child: Text('Sticker composition saved to ${e.title}.', style: TextStyle(fontSize: 11, color: c.primary))),
      ]),
    );
  }
}
