import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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

    Widget row(String title, String? sub, Widget trailing, {VoidCallback? onTap}) => InkWell(
          onTap: onTap,
          child: Padding(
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
        ));

    return ScreenScaffold(
      bottom: FloatingNav(index: -1, onAdd: () => openQuickAdd(context)),
      header: const TopBar(title: 'Settings'),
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
            InkWell(
              onTap: () => _editProfile(context, store),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Text('Edit profile', style: TextStyle(fontFamily: kUi, fontSize: 12.5, fontWeight: FontWeight.w600, color: c.primary)),
              ),
            ),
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
          row('Export coffee journal', 'Copy as CSV to clipboard', Icon(Icons.chevron_right_rounded, size: 18, color: c.muted), onTap: () => _exportCsv(context, store)),
          row('About Brewlog', 'Version 1.0.0', Icon(Icons.chevron_right_rounded, size: 18, color: c.muted), onTap: () => _about(context)),
        ]),
        const SizedBox(height: 24),
        Center(child: Text('Brewlog 1.0.0 · Made for slower mornings.', style: TextStyle(fontSize: 11, color: c.muted))),
        const SizedBox(height: 8),
      ]),
    );
  }

  Future<void> _editProfile(BuildContext context, AppStore store) async {
    final nameCtrl = TextEditingController(text: store.settings.name);
    final emailCtrl = TextEditingController(text: store.settings.email);
    await showSheet(context, (ctx) {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('PROFILE'),
        const SizedBox(height: 6),
        Text('Edit profile', style: Theme.of(ctx).textTheme.headlineMedium),
        const SizedBox(height: 16),
        AppTextField(label: 'Name', controller: nameCtrl),
        const SizedBox(height: 12),
        AppTextField(label: 'Email', controller: emailCtrl),
        const SizedBox(height: 20),
        Btn(label: 'Save profile', block: true, onTap: () {
          store.updateSettings((st) {
            final n = nameCtrl.text.trim();
            if (n.isNotEmpty) st.name = n;
            st.email = emailCtrl.text.trim();
          });
          Navigator.pop(ctx);
        }),
      ]);
    });
    nameCtrl.dispose();
    emailCtrl.dispose();
  }

  Future<void> _exportCsv(BuildContext context, AppStore store) async {
    String q(String? v) => '"${(v ?? '').replaceAll('"', '""')}"';
    final rows = <String>['date,time,kind,title,cafe,bean,cups,dose_g,price,rating,notes'];
    for (final e in store.entries) {
      final bean = e.beanId == null ? '' : (store.beans.where((b) => b.id == e.beanId).firstOrNull?.name ?? '');
      rows.add([q(dayKey(e.at)), q(timeLabel(e.at)), q(e.kind), q(e.title), q(e.cafe), q(bean), '${e.cups}', '${e.doseG ?? ''}', e.price.toStringAsFixed(0), '${e.rating}', q(e.notes)].join(','));
    }
    await Clipboard.setData(ClipboardData(text: rows.join('\n')));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Copied ${store.entries.length} entries as CSV'),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Future<void> _about(BuildContext context) async {
    await showSheet(context, (ctx) {
      final c = ctx.c;
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('ABOUT'),
        const SizedBox(height: 6),
        Text('Brewlog 1.0.0', style: Theme.of(ctx).textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text('A quiet coffee journal. Log brews and café cups, track your beans, see what coffee costs. Everything stays on this device.', style: TextStyle(fontSize: 13, height: 1.45, color: c.muted)),
        const SizedBox(height: 12),
        Text('Made for slower mornings.', style: TextStyle(fontSize: 12, color: c.muted)),
      ]);
    });
  }
}
