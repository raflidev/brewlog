import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../theme.dart';

class StatusBar extends StatefulWidget {
  const StatusBar({super.key});
  @override
  State<StatusBar> createState() => _StatusBarState();
}

class _StatusBarState extends State<StatusBar> {
  Timer? _t;
  DateTime _now = DateTime.now();
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 20), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 14, 26, 6),
      child: Row(
        children: [
          Text('${_now.hour}:${_now.minute.toString().padLeft(2, '0')}', style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
          const Spacer(),
          Icon(Icons.signal_cellular_alt_rounded, size: 15, color: c.espresso),
          const SizedBox(width: 4),
          Icon(Icons.wifi_rounded, size: 15, color: c.espresso),
          const SizedBox(width: 4),
          Icon(Icons.battery_full_rounded, size: 17, color: c.espresso),
        ],
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool solid;
  final double size;
  final String? label;
  const RoundIconButton({super.key, required this.icon, this.onTap, this.solid = false, this.size = 40, this.label});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: solid ? c.primary : c.surface,
            shape: BoxShape.circle,
            border: Border.all(color: solid ? c.primary : c.border),
          ),
          child: Icon(icon, size: size * 0.46, color: solid ? c.onPrimary : c.espresso),
        ),
      ),
    );
  }
}

class TopBar extends StatelessWidget {
  final String? title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool hideBack;
  const TopBar({super.key, this.title, this.trailing, this.onBack, this.hideBack = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
      child: Row(
        children: [
          if (!hideBack)
            RoundIconButton(
              icon: Icons.chevron_left_rounded,
              label: 'Back',
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
            )
          else
            const SizedBox(width: 40),
          const SizedBox(width: 12),
          Expanded(child: Text(title ?? '', style: Theme.of(context).textTheme.titleMedium)),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? border;
  final double radius;
  final bool shadow;
  final VoidCallback? onTap;
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.border, this.radius = 20, this.shadow = true, this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border ?? c.border),
        boxShadow: shadow ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 4))] : null,
      ),
      child: child,
    );
    if (onTap == null) return box;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(radius), child: box);
  }
}

enum PillTone { neutral, green, glass, soft }

class Pill extends StatelessWidget {
  final String text;
  final PillTone tone;
  final Widget? leading;
  final double fontSize;
  const Pill(this.text, {super.key, this.tone = PillTone.neutral, this.leading, this.fontSize = 11.5});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bg = switch (tone) {
      PillTone.neutral => c.surfaceMuted,
      PillTone.green => c.primarySoft,
      PillTone.soft => c.caramelSoft,
      PillTone.glass => Colors.white.withValues(alpha: 0.92),
    };
    final fg = switch (tone) {
      PillTone.neutral => c.espresso,
      PillTone.green => c.primary,
      PillTone.soft => c.espresso,
      PillTone.glass => const Color(0xFF1B1F1C),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (leading != null) ...[leading!, const SizedBox(width: 4)],
        Text(text, style: TextStyle(fontFamily: kUi, fontSize: fontSize, fontWeight: FontWeight.w600, color: fg)),
      ]),
    );
  }
}

class Btn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final String kind; // primary | ghost | soft | danger
  final IconData? icon;
  final bool block;
  final bool small;
  const Btn({super.key, required this.label, this.onTap, this.kind = 'primary', this.icon, this.block = false, this.small = false});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bg = kind == 'primary' ? c.primary : kind == 'soft' ? c.primarySoft : kind == 'danger' ? c.dangerSoft : c.surface;
    final fg = kind == 'primary' ? c.onPrimary : kind == 'soft' ? c.primary : kind == 'danger' ? c.danger : c.espresso;
    final border = (kind == 'ghost' || kind == 'danger') ? Border.all(color: kind == 'danger' ? Colors.transparent : c.border) : null;
    final child = Container(
      height: small ? 38 : 50,
      padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(small ? 12 : 16), border: border),
      child: Row(
        mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: small ? 15 : 17, color: fg), const SizedBox(width: 6)],
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kUi, fontSize: small ? 12.5 : 14.5, fontWeight: FontWeight.w600, color: fg)),
          ),
        ],
      ),
    );
    return Opacity(opacity: onTap == null ? 0.45 : 1, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(small ? 12 : 16), child: child));
  }
}

class ChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  const ChipPill(this.label, {super.key, this.selected = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? c.primary : c.border),
        ),
        child: Text(label, style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? c.onPrimary : c.espresso)),
      ),
    );
  }
}

class Segmented extends StatelessWidget {
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  final bool expand;
  final double pad;
  final double fontSize;
  const Segmented({super.key, required this.options, required this.value, required this.onChanged, this.expand = true, this.pad = 12, this.fontSize = 12.5});

  Widget _item(BuildContext context, String o) {
    final c = context.c;
    final on = o == value;
    return InkWell(
      onTap: () => onChanged(o),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: pad, vertical: 8),
        decoration: BoxDecoration(
          color: on ? c.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: on ? [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2))] : null,
        ),
        alignment: Alignment.center,
        child: Text(
          o,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(fontFamily: kUi, fontSize: fontSize, fontWeight: on ? FontWeight.w600 : FontWeight.w500, color: on ? c.primary : c.muted),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final box = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final o in options)
            if (expand) Expanded(child: _item(context, o)) else _item(context, o),
        ],
      ),
    );
    if (expand) return box;
    return SingleChildScrollView(scrollDirection: Axis.horizontal, padding: EdgeInsets.zero, child: box);
  }
}

class Stars extends StatelessWidget {
  final double value;
  final double size;
  const Stars(this.value, {super.key, this.size = 12});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.star_border_rounded, size: size, color: c.star),
      const SizedBox(width: 3),
      Text(value.toStringAsFixed(1), style: TextStyle(fontFamily: kUi, fontSize: size - 1, fontWeight: FontWeight.w600, color: c.star)),
    ]);
  }
}

class SectionHead extends StatelessWidget {
  final String title;
  final String? linkLabel;
  final VoidCallback? onLink;
  final List<Widget> badges;
  const SectionHead(this.title, {super.key, this.linkLabel, this.onLink, this.badges = const []});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24)),
          if (badges.isNotEmpty) ...[const SizedBox(width: 8), ...badges],
          const Spacer(),
          if (linkLabel != null)
            InkWell(
              onTap: onLink,
              child: Text(linkLabel!, style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.primary)),
            ),
        ],
      ),
    );
  }
}

class Eyebrow extends StatelessWidget {
  final String text;
  final bool green;
  const Eyebrow(this.text, {super.key, this.green = false});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Text(text, style: TextStyle(fontFamily: kUi, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 1.3, color: green ? c.primary : c.muted));
  }
}

Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder, {Color? bg, bool isDark = false}) {
  final c = context.c;
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: const Color(0x800F0C0A),
    builder: (ctx) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 430, maxHeight: MediaQuery.of(ctx).size.height * 0.92),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? c.editorBg : (bg ?? c.bg),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 44, height: 5, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: isDark ? c.editorBorder : c.border, borderRadius: BorderRadius.circular(999))),
              builder(ctx),
            ],
          ),
        ),
      ),
    ),
  );
}

class AppTextField extends StatelessWidget {
  final String? label;
  final TextEditingController controller;
  final String? hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final String? prefixText;
  final ValueChanged<String>? onChanged;
  const AppTextField({super.key, this.label, required this.controller, this.hint, this.maxLines = 1, this.keyboardType, this.suffix, this.prefixText, this.onChanged});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final field = TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: TextStyle(fontFamily: kUi, fontSize: 14, color: c.espresso),
      cursorColor: c.primary,
      decoration: InputDecoration(
        hintText: hint,
        prefixText: prefixText,
        suffixIcon: suffix,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        filled: true,
        fillColor: c.surface,
        hintStyle: TextStyle(color: c.muted, fontSize: 13),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.primary, width: 1.4)),
      ),
    );
    if (label == null) return field;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(bottom: 6), child: Eyebrow(label!.toUpperCase())),
      field,
    ]);
  }
}

class StepperRow extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final int step, min, max;
  final String Function(int)? format;
  const StepperRow({super.key, required this.value, required this.onChanged, this.step = 1, this.min = 0, this.max = 99999, this.format});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget btn(IconData i, VoidCallback f, String label) => Semantics(
          button: true,
          label: label,
          child: InkWell(
            onTap: f,
            borderRadius: BorderRadius.circular(10),
            child: Container(width: 32, height: 32, decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(10)), child: Icon(i, size: 15, color: c.espresso)),
          ),
        );
    return Row(mainAxisSize: MainAxisSize.min, children: [
      btn(Icons.remove_rounded, () => onChanged((value - step).clamp(min, max)), 'Decrease'),
      Container(
        constraints: const BoxConstraints(minWidth: 60),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        child: Text(format?.call(value) ?? '$value', maxLines: 1, softWrap: false, style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso)),
      ),
      btn(Icons.add_rounded, () => onChanged((value + step).clamp(min, max)), 'Increase'),
    ]);
  }
}

class BrewSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const BrewSwitch({super.key, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 46,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: value ? c.primary : c.border, borderRadius: BorderRadius.circular(999)),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 160),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(width: 22, height: 22, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 3)])),
        ),
      ),
    );
  }
}

class NetworkOrAssetImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double? width, height;
  final BorderRadius? radius;
  const NetworkOrAssetImage(this.path, {super.key, this.fit = BoxFit.cover, this.width, this.height, this.radius});
  @override
  Widget build(BuildContext context) {
    Widget img;
    if (path.startsWith('data:') || path.startsWith('http')) {
      img = Image.network(path, fit: fit, width: width, height: height);
    } else {
      img = Image.asset(path, fit: fit, width: width, height: height);
    }
    if (radius != null) return ClipRRect(borderRadius: radius!, child: img);
    return img;
  }
}
