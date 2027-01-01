import 'package:material_ui/material_ui.dart';
import '../theme.dart';
import 'beans_screen.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'journal_screen.dart';
import 'shell.dart';

/// Lets any screen, including pushed routes outside the shell subtree, drive
/// the persistent tabs. RootShell attaches its handlers on mount.
class ShellController {
  void Function(int tab)? _go;
  void Function(String tab, String? day)? _goJournal;

  void go(int tab) => _go?.call(tab);
  void goJournal(String tab, String? day) => _goJournal?.call(tab, day);
  void attach(void Function(int) go, void Function(String, String?) goJournal) {
    _go = go;
    _goJournal = goJournal;
  }
}

final shell = ShellController();

/// One persistent Scaffold: the four tabs stay alive underneath, the bottom
/// nav sits above them as a single widget and never fades or scales when a tab
/// changes. Tab order: 0 Home, 1 Beans, 2 Journal, 3 Insights.
class RootShell extends StatefulWidget {
  const RootShell({super.key});
  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int tab = 0;
  String journalTab = 'Stickers';
  String? journalDay;
  Key journalKey = UniqueKey();
  static const _visualToTab = {0: 0, 1: 1, 3: 2, 4: 3};
  final List<ScrollController> _scrolls = List.generate(4, (_) => ScrollController());

  void go(int i) {
    if (i == tab) {
      // Re-tapping the current tab brings the page back to the top, like
      // every other bottom-nav app. Nothing else changes.
      final ctrl = _scrolls[i];
      if (ctrl.hasClients && ctrl.offset > 0) {
        ctrl.animateTo(0, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
      }
      return;
    }
    setState(() => tab = i);
  }

  void goJournal(String initialTab, String? day) {
    setState(() {
      journalTab = initialTab;
      journalDay = day;
      journalKey = UniqueKey();
      tab = 2;
    });
  }

  @override
  void initState() {
    super.initState();
    shell.attach(go, goJournal);
  }

  @override
  void dispose() {
    shell.attach((_) {}, (_, __) {});
    for (final c in _scrolls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomeScreen(),
      const BeansScreen(),
      JournalScreen(key: journalKey, initialTab: journalTab, day: journalDay),
      const InsightsScreen(),
    ];
    return PopScope(
        canPop: tab == 0,
        onPopInvokedWithResult: (didPop, _) {
          // Android back from a secondary tab returns to Home before leaving
          // the app.
          if (!didPop && tab != 0) go(0);
        },
        child: Scaffold(
        backgroundColor: context.c.bg,
        body: Stack(children: [
          for (var i = 0; i < pages.length; i++)
            Positioned.fill(
              child: IgnorePointer(
                ignoring: tab != i,
                child: ExcludeSemantics(
                  excluding: tab != i,
                  // No TickerMode here: muting the outgoing page's ticker
                  // freezes its fade-out at opacity 1, so it stays painted on
                  // top of the tab you switched to.
                  child: AnimatedOpacity(
                    opacity: tab == i ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: PrimaryScrollController(controller: _scrolls[i], child: pages[i]),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingNav(
              index: tab == 0 ? 0 : tab == 1 ? 1 : tab == 2 ? 3 : 4,
              onSelect: (visual) {
                final t = _visualToTab[visual];
                if (t != null) go(t);
              },
              onAdd: () => openQuickAdd(context),
            ),
          ),
        ]),
        ),
    );
  }
}
