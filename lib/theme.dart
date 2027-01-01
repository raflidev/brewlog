import 'package:material_ui/material_ui.dart';

/// Brewlog palette — the exact tokens from brewlog-coffee-journal.pen.
@immutable
class BrewColors extends ThemeExtension<BrewColors> {
  final Color bg, surface, primary, espresso, sage, caramel, border, muted;
  final Color primarySoft, caramelSoft, surfaceMuted, onPrimary;
  final Color heat0, heat1, heat2, heat3, heat4;
  final Color star, danger, dangerSoft;
  final Color editorBg, editorSurface, editorBorder, onDark;

  const BrewColors({
    required this.bg,
    required this.surface,
    required this.primary,
    required this.espresso,
    required this.sage,
    required this.caramel,
    required this.border,
    required this.muted,
    required this.primarySoft,
    required this.caramelSoft,
    required this.surfaceMuted,
    required this.onPrimary,
    required this.heat0,
    required this.heat1,
    required this.heat2,
    required this.heat3,
    required this.heat4,
    required this.star,
    required this.danger,
    required this.dangerSoft,
    required this.editorBg,
    required this.editorSurface,
    required this.editorBorder,
    required this.onDark,
  });

  static const light = BrewColors(
    bg: Color(0xFFF7F5F0),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF245C40),
    espresso: Color(0xFF30241C),
    sage: Color(0xFFA8BBA3),
    caramel: Color(0xFFC49A6C),
    border: Color(0xFFE8E5DE),
    muted: Color(0xFF78716C),
    primarySoft: Color(0xFFE8F0EA),
    caramelSoft: Color(0xFFF5EBDD),
    surfaceMuted: Color(0xFFF1EEE7),
    onPrimary: Color(0xFFFFFFFF),
    heat0: Color(0xFFEBEDE8),
    heat1: Color(0xFFC9E4BC),
    heat2: Color(0xFF91C78B),
    heat3: Color(0xFF4B9963),
    heat4: Color(0xFF245C40),
    star: Color(0xFFD8A13E),
    danger: Color(0xFFB54A35),
    dangerSoft: Color(0xFFF8E7E2),
    editorBg: Color(0xFF16120F),
    editorSurface: Color(0xFF241D18),
    editorBorder: Color(0xFF3A322B),
    onDark: Color(0xFFFBF8F2),
  );

  static const dark = BrewColors(
    bg: Color(0xFF14120F),
    surface: Color(0xFF1E1B17),
    primary: Color(0xFF7BB892),
    espresso: Color(0xFFF5EFE6),
    sage: Color(0xFF8FA78B),
    caramel: Color(0xFFD5B085),
    border: Color(0xFF6B6155),
    muted: Color(0xFFA9A29A),
    primarySoft: Color(0xFF22372A),
    caramelSoft: Color(0xFF3B2D1F),
    surfaceMuted: Color(0xFF27231E),
    onPrimary: Color(0xFF102417),
    heat0: Color(0xFF26231F),
    heat1: Color(0xFF2A4A36),
    heat2: Color(0xFF356B48),
    heat3: Color(0xFF4C9462),
    heat4: Color(0xFF7CC594),
    star: Color(0xFFD8A13E),
    danger: Color(0xFFB54A35),
    dangerSoft: Color(0xFF3A211B),
    editorBg: Color(0xFF16120F),
    editorSurface: Color(0xFF241D18),
    editorBorder: Color(0xFF3A322B),
    onDark: Color(0xFFFBF8F2),
  );

  @override
  BrewColors copyWith() => this;

  @override
  BrewColors lerp(ThemeExtension<BrewColors>? other, double t) {
    if (other is! BrewColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return BrewColors(
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      primary: l(primary, other.primary),
      espresso: l(espresso, other.espresso),
      sage: l(sage, other.sage),
      caramel: l(caramel, other.caramel),
      border: l(border, other.border),
      muted: l(muted, other.muted),
      primarySoft: l(primarySoft, other.primarySoft),
      caramelSoft: l(caramelSoft, other.caramelSoft),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      onPrimary: l(onPrimary, other.onPrimary),
      heat0: l(heat0, other.heat0),
      heat1: l(heat1, other.heat1),
      heat2: l(heat2, other.heat2),
      heat3: l(heat3, other.heat3),
      heat4: l(heat4, other.heat4),
      star: l(star, other.star),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      editorBg: l(editorBg, other.editorBg),
      editorSurface: l(editorSurface, other.editorSurface),
      editorBorder: l(editorBorder, other.editorBorder),
      onDark: l(onDark, other.onDark),
    );
  }
}

extension BrewCtx on BuildContext {
  BrewColors get c => Theme.of(this).extension<BrewColors>()!;
}

const kDisplay = 'Plus Jakarta Sans';
const kUi = 'Plus Jakarta Sans';

/// Soft slide + fade for pushed routes. Replaces the platform zoom "pop"
/// (Android 14 predictive-back zoom, web default) with something calmer.
class BrewPageTransitionsBuilder extends PageTransitionsBuilder {
  const BrewPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.045, 0), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}

const kPageTransitions = PageTransitionsTheme(builders: {
  TargetPlatform.android: BrewPageTransitionsBuilder(),
  TargetPlatform.iOS: BrewPageTransitionsBuilder(),
  TargetPlatform.macOS: BrewPageTransitionsBuilder(),
  TargetPlatform.linux: BrewPageTransitionsBuilder(),
  TargetPlatform.windows: BrewPageTransitionsBuilder(),
  TargetPlatform.fuchsia: BrewPageTransitionsBuilder(),
});

ThemeData _base(BrewColors c, Brightness b) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: b,
    fontFamily: kUi,
    scaffoldBackgroundColor: c.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: c.border,
    pageTransitionsTheme: kPageTransitions,
  );
  final text = base.textTheme.apply(bodyColor: c.espresso, displayColor: c.espresso).copyWith(
        displayLarge: TextStyle(fontFamily: kDisplay, fontSize: 34, height: 1.05, letterSpacing: -0.5, color: c.espresso, fontWeight: FontWeight.w700),
        displayMedium: TextStyle(fontFamily: kDisplay, fontSize: 30, height: 1.08, letterSpacing: -0.3, color: c.espresso, fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(fontFamily: kDisplay, fontSize: 23, height: 1.15, letterSpacing: -0.2, color: c.espresso, fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontFamily: kDisplay, fontSize: 20, height: 1.2, letterSpacing: -0.2, color: c.espresso, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.1, color: c.espresso),
        bodyMedium: TextStyle(fontFamily: kUi, fontSize: 14, height: 1.45, color: c.espresso),
        bodySmall: TextStyle(fontFamily: kUi, fontSize: 12, height: 1.4, color: c.muted),
        labelSmall: TextStyle(fontFamily: kUi, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 1.2, color: c.muted),
      );
  return base.copyWith(
    textTheme: text,
    colorScheme: base.colorScheme.copyWith(primary: c.primary, surface: c.surface, onSurface: c.espresso),
    extensions: [c],
  );
}

ThemeData brewLight() => _base(BrewColors.light, Brightness.light);
ThemeData brewDark() => _base(BrewColors.dark, Brightness.dark);
