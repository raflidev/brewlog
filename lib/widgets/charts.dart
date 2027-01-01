import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../theme.dart';

Color heatColor(BrewColors c, int cups) {
  switch (cups.clamp(0, 4)) {
    case 0:
      return c.heat0;
    case 1:
      return c.heat1;
    case 2:
      return c.heat2;
    case 3:
      return c.heat3;
    default:
      return c.heat4;
  }
}

class Heatmap extends StatelessWidget {
  final List<DayCups> days;
  final double cell, gap;
  final void Function(DayCups d)? onTap;
  const Heatmap(this.days, {super.key, this.cell = 8, this.gap = 3, this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final pad = days.isEmpty ? 0 : days.first.date.weekday % 7; // Sunday-first offset
    final cells = <DayCups?>[...List<DayCups?>.filled(pad, null), ...days];
    final cols = (cells.length / 7).ceil();
    final w = cols * (cell + gap) - gap;
    final h = 7 * (cell + gap) - gap;
    return SizedBox(
      width: w,
      height: h,
      child: Stack(children: [
        for (var i = 0; i < cells.length; i++)
          if (cells[i] != null)
            Positioned(
              left: (i ~/ 7) * (cell + gap),
              top: (i % 7) * (cell + gap),
              child: GestureDetector(
                onTap: onTap == null ? null : () => onTap!(cells[i]!),
                child: Container(width: cell, height: cell, decoration: BoxDecoration(color: heatColor(c, cells[i]!.cups), borderRadius: BorderRadius.circular(2))),
              ),
            ),
      ]),
    );
  }
}

/// Month labels above the heatmap track.
class HeatMonths extends StatelessWidget {
  final List<DayCups> days;
  final double colWidth;
  const HeatMonths(this.days, {super.key, this.colWidth = 14});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final weeks = math.max(1, (days.length / 7).ceil());
    var last = -1;
    final kids = <Widget>[];
    for (var i = 0; i < days.length; i++) {
      final m = days[i].date.month;
      if (m != last) {
        kids.add(Positioned(
          left: (i ~/ 7) * colWidth,
          child: Text(kMonths[m - 1], style: TextStyle(fontFamily: kUi, fontSize: 10, color: c.muted)),
        ));
        last = m;
      }
    }
    return SizedBox(height: 16, width: weeks * colWidth, child: Stack(children: kids));
  }
}

class HeatLegend extends StatelessWidget {
  const HeatLegend({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text('Less', style: TextStyle(fontSize: 10, color: c.muted)),
      const SizedBox(width: 4),
      for (var i = 0; i < 5; i++)
        Container(width: 7, height: 7, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: heatColor(c, i), borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 4),
      Text('More', style: TextStyle(fontSize: 10, color: c.muted)),
    ]);
  }
}

class BarDatum {
  final String label;
  final double value;
  final String? sub;
  BarDatum(this.label, this.value, [this.sub]);
}

class BarsChart extends StatelessWidget {
  final List<BarDatum> data;
  final double height;
  final bool highlightLast;
  const BarsChart(this.data, {super.key, this.height = 110, this.highlightLast = false});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final maxV = data.fold<double>(1, (m, d) => math.max(m, d.value));
    const labelH = 24.0;
    final barMax = math.max(10.0, height - labelH);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < data.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (data[i].sub != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(data[i].sub!, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: c.espresso)),
                      ),
                    Container(
                      height: math.max(4.0, barMax * (data[i].value / maxV)),
                      decoration: BoxDecoration(
                        color: highlightLast && i == data.length - 1 ? c.primary : c.primarySoft,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(3)),
                      ),
                    ),
                    SizedBox(
                      height: labelH,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(data[i].label, maxLines: 1, softWrap: false, style: TextStyle(fontSize: 10, color: c.muted)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color color, fill;
  LineChartPainter(this.values, this.color, this.fill);
  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxV = values.reduce(math.max);
    final minV = values.reduce(math.min);
    final range = math.max(1e-9, (maxV - minV));
    final padX = 8.0, padTop = 10.0, padBottom = 8.0;
    final pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1 ? size.width / 2 : padX + i * (size.width - padX * 2) / (values.length - 1);
      final y = padTop + (1 - (values[i] - minV) / range) * (size.height - padTop - padBottom);
      pts.add(Offset(x, y));
    }
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final p0 = pts[i - 1], p1 = pts[i];
      final cx = (p0.dx + p1.dx) / 2;
      line.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }
    final area = Path.from(line)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = fill.withValues(alpha: 0.7));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < pts.length; i++) {
      final last = i == pts.length - 1;
      canvas.drawCircle(pts[i], last ? 4 : 2.6, Paint()..color = Colors.white);
      canvas.drawCircle(
        pts[i],
        last ? 4 : 2.6,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant LineChartPainter old) => old.values != values;
}

class DonutPainter extends CustomPainter {
  final double pct;
  final Color color, track;
  DonutPainter(this.pct, this.color, this.track);
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.12;
    final rect = Offset.zero & size;
    final r = Rect.fromCircle(center: rect.center, radius: size.width / 2 - stroke / 2 - 1);
    canvas.drawArc(r, 0, math.pi * 2, false, Paint()..color = track..style = PaintingStyle.stroke..strokeWidth = stroke);
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * (pct.clamp(0, 100) / 100),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant DonutPainter old) => old.pct != pct;
}

class Donut extends StatelessWidget {
  final double pct;
  final String? label;
  final double size;
  final Color? color, track;
  final double labelSize;
  const Donut({super.key, required this.pct, this.label, this.size = 92, this.color, this.track, this.labelSize = 14});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: DonutPainter(pct, color ?? c.primary, track ?? c.primarySoft),
        child: Center(
          child: label == null
              ? null
              : Text(label!, style: TextStyle(fontFamily: kUi, fontSize: labelSize, fontWeight: FontWeight.w700, color: c.espresso)),
        ),
      ),
    );
  }
}

class StackBar extends StatelessWidget {
  final List<({String label, double value, Color color})> parts;
  final double height;
  const StackBar(this.parts, {super.key, this.height = 10});
  @override
  Widget build(BuildContext context) {
    final total = parts.fold<double>(0, (s, p) => s + p.value);
    if (total <= 0) return Container(height: height, decoration: BoxDecoration(color: context.c.surfaceMuted, borderRadius: BorderRadius.circular(999)));
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
        child: Row(children: [
          for (final p in parts)
            if (p.value > 0)
              Expanded(
                flex: math.max(1, (p.value / total * 1000).round()),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 1), child: Container(color: p.color)),
              ),
        ]),
      ),
    );
  }
}
