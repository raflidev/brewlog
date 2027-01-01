import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = context.c;
    final s = store.settings;

    Widget group(String label, List<Widget> rows) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 20, bottom: 8), child: Eyebrow(label)),
          CardBox(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2), child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[if (i > 0) Divider(color: c.border, height: 1), rows[i]],
          ])),
        ]);

    Widget row(String title, String? sub, Widget trailing) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w500, color: c.espresso)),
                if (sub != null) Text(sub, style: TextStyle(fontSize: 11.5, color: c.muted)),
              ]),
            ),
            trailing,
          ]),
        );

    return ScreenScaffold(
      bottom: FloatingNav(index: -1, onAdd: () => openQuickAdd(context)),
      header: const TopBar(title: 'Settings', hideBack: true),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        CardBox(
          child: Row(children: [
            ClipOval(child: Image.asset('assets/img/avatar.jpg', width: 56, height: 56, fit: BoxFit.cover)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name, style: TextStyle(fontFamily: kUi, fontSize: 16, fontWeight: FontWeight.w600, color: c.espresso)),
                Text(s.email, style: TextStyle(fontSize: 11.5, color: c.muted)),
              ]),
            ),
            Text('Edit profile', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.primary)),
          ]),
        ),
        group('COFFEE PROFILE', [
          row('Default brew dose', null, StepperRow(value: s.doseG, min: 5, max: 40, format: (v) => '$v g', onChanged: (v) => store.updateSettings((st) => st.doseG = v))),
          row(
            'Favorite brew method',
            null,
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: s.method,
                isDense: true,
                style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso),
                items: kMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (v) => store.updateSettings((st) => st.method = v!),
              ),
            ),
          ),
          row(
            'Monthly coffee budget',
            null,
            StepperRow(value: s.budget.round(), min: 100000, max: 10000000, step: 50000, format: (v) => rp(v), onChanged: (v) => store.updateSettings((st) => st.budget = v.toDouble())),
          ),
        ]),
        group('APPEARANCE', [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Segmented(
              options: const ['Light', 'Dark', 'Auto'],
              value: s.theme == 'light' ? 'Light' : s.theme == 'dark' ? 'Dark' : 'Auto',
              onChanged: (v) => store.updateSettings((st) => st.theme = v.toLowerCase()),
            ),
          ),
        ]),
        group('REMINDERS & STOCK', [
          row('Daily brew reminder', '${s.reminderAt} · a gentle nudge', BrewSwitch(value: s.reminderOn, onChanged: (v) => store.updateSettings((st) => st.reminderOn = v))),
          row('Low stock alert', 'When a bag drops below 20%', BrewSwitch(value: s.lowStockOn, onChanged: (v) => store.updateSettings((st) => st.lowStockOn = v))),
        ]),
        group('UNITS & FORMATS', [
          row('Measurements', null, Text('g · ml · °C', style: TextStyle(fontSize: 13, color: c.muted))),
          row('Currency', null, Text('IDR (Rp)', style: TextStyle(fontSize: 13, color: c.muted))),
        ]),
        group('DATA & ABOUT', [
          row('Export coffee journal', 'CSV or photo archive', Icon(Icons.chevron_right_rounded, size: 18, color: c.muted)),
          row('About Brewlog', 'Version 1.0.0', Icon(Icons.chevron_right_rounded, size: 18, color: c.muted)),
        ]),
        const SizedBox(height: 24),
        Center(child: Text('Brewlog 1.0.0 · Made for slower mornings.', style: TextStyle(fontSize: 11, color: c.muted))),
        const SizedBox(height: 8),
      ]),
    );
  }
}
