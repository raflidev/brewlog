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
          bottom: false,
          child: Column(children: [
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Semantics(
                  button: true,
                  label: 'Close',
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    customBorder: const CircleBorder(),
                    child: Container(width: 34, height: 34, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.07), shape: BoxShape.circle), child: Icon(Icons.close_rounded, size: 17, color: c.onDark)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text('Auto crop', style: TextStyle(fontFamily: kUi, fontSize: 14.5, fontWeight: FontWeight.w600, color: c.onDark))),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8), child: Text('Retake', style: TextStyle(fontFamily: kUi, fontSize: 11.5, fontWeight: FontWeight.w500, color: c.sage))),
                ),
              ]),
            ),
            SizedBox(
              height: 452,
              child: Stack(children: [
                const Positioned.fill(child: ColoredBox(color: Color(0xFF0E0B09))),
                Center(child: ClipRRect(borderRadius: BorderRadius.circular(22), child: NetworkOrAssetImage(e.cover, width: 285, height: 356))),
                Positioned(
                  left: 58,
                  top: 63,
                  child: Container(
                    height: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    decoration: BoxDecoration(color: const Color(0xC916120F), borderRadius: BorderRadius.circular(13)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.check_rounded, size: 12, color: c.sage),
                      const SizedBox(width: 5),
                      Text('Cup detected · auto-cropped', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: c.onDark)),
                    ]),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(color: c.editorSurface, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('AUTO CROP COMPLETE', style: TextStyle(fontFamily: kUi, fontSize: 9.2, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: c.onDark)),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.check_rounded, size: 12, color: c.sage),
                        const SizedBox(width: 4),
                        Text('Sticker ready', style: TextStyle(fontFamily: kUi, fontSize: 9.5, fontWeight: FontWeight.w600, color: c.sage)),
                      ]),
                    ]),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(18)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      child: Column(children: [
                        _checkRow(c, 'Cup detected', 'Subject centered, edges clear'),
                        _checkRow(c, 'Auto crop · 4:5', 'Tight, balanced frame, no adjustments needed'),
                        _checkRow(c, 'Background removed', 'Clean cutout, ready to become a sticker'),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Icon(Icons.auto_awesome_rounded, size: 12, color: c.sage),
                      const SizedBox(width: 5),
                      Expanded(child: Text('No manual crop needed, save and it becomes a sticker.', style: TextStyle(fontSize: 10, height: 1.3, color: c.onDark))),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      SizedBox(
                        width: 112,
                        height: 46,
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(14)),
                            alignment: Alignment.center,
                            child: Text('Retake', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.onDark)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: InkWell(
                            onTap: () => setState(() => crop = false),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              decoration: BoxDecoration(color: c.onDark, borderRadius: BorderRadius.circular(14)),
                              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Icon(Icons.auto_awesome_rounded, size: 16, color: c.editorBg),
                                const SizedBox(width: 7),
                                Text('Save & make sticker', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.editorBg)),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ]),
                  ]),
                ),
              ),
            ),
          ]),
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
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFFDF9),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 12))],
                    ),
                    child: ClipOval(child: NetworkOrAssetImage(e.cover)),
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
              Text('Auto cup · 1 layer', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(height: 8),
            Text('Auto-cropped from your photo', style: TextStyle(fontSize: 11, color: c.muted)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                ClipOval(child: NetworkOrAssetImage(e.cover, width: 34, height: 34)),
                const SizedBox(width: 10),
                Text('Cup sticker', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.espresso)),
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

  Widget _checkRow(BrewColors c, String title, String sub) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(color: Color(0x26A8BBA3), shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: 12, color: c.sage),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontFamily: kUi, fontSize: 11.6, fontWeight: FontWeight.w600, color: c.onDark)),
              const SizedBox(height: 1),
              Text(sub, style: TextStyle(fontSize: 9.8, color: c.onDark.withValues(alpha: 0.7))),
            ]),
          ),
        ]),
      );
}
