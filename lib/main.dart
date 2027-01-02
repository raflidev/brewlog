import 'package:material_ui/material_ui.dart';
import 'store.dart';
import 'theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/root_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BrewlogApp());
}

class BrewlogApp extends StatefulWidget {
  /// Optional store for tests; the app creates its own otherwise.
  final AppStore? store;
  const BrewlogApp({super.key, this.store});
  @override
  State<BrewlogApp> createState() => _BrewlogAppState();
}

class _BrewlogAppState extends State<BrewlogApp> {
  late final AppStore store = widget.store ?? AppStore();

  @override
  void initState() {
    super.initState();
    store.init();
  }

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final pref = store.settings.theme;
          final mode = pref == 'dark' ? ThemeMode.dark : (pref == 'auto' ? ThemeMode.system : ThemeMode.light);
          return MaterialApp(
            title: 'Brewlog',
            debugShowCheckedModeBanner: false,
            theme: brewLight(),
            darkTheme: brewDark(),
            themeMode: mode,
            builder: (context, child) {
              final w = MediaQuery.of(context).size.width;
              if (w <= 540) return child ?? const SizedBox();
              final dark = Theme.of(context).brightness == Brightness.dark;
              return ColoredBox(
                color: dark ? const Color(0xFF0A0908) : const Color(0xFFE6E2D9),
                child: Center(
                  child: SizedBox(
                    width: 430,
                    child: ClipRect(child: child),
                  ),
                ),
              );
            },
            home: store.loaded ? (store.settings.hasProfile ? const RootShell() : const OnboardingScreen()) : const _Splash(),
          );
        },
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 56, height: 56, decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle), child: Icon(Icons.coffee_rounded, size: 26, color: c.onPrimary)),
          const SizedBox(height: 14),
          Text('Brewlog', style: TextStyle(fontFamily: kDisplay, fontSize: 24, color: c.espresso)),
        ]),
      ),
    );
  }
}
