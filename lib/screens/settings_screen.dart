import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../updater.dart';
import '../widgets/common.dart';
import 'shell.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  PackageInfo? _pkg;
  bool _checking = false;
  ReleaseInfo? _release;
  double? _progress;
  String? _readyPath;
  bool _installing = false;
  String? _updateMsg;
  bool _upToDate = false;

  @override
  void initState() {
    super.initState();
    Updater.appInfo().then((p) {
      if (mounted) setState(() => _pkg = p);
    }).catchError((_) {});
  }

  Future<void> _checkUpdate() async {
    if (!Updater.inAppInstall) {
      await launchUrl(Uri.parse(Updater.releasesPage), mode: LaunchMode.externalApplication);
      return;
    }
    setState(() {
      _checking = true;
      _updateMsg = null;
      _upToDate = false;
      _release = null;
      _readyPath = null;
    });
    try {
      final info = await Updater.appInfo();
      final rel = await Updater.latest();
      if (!mounted) return;
      if (Updater.compareVersions(rel.version, info.version) > 0 && rel.apkUrl.isNotEmpty) {
        setState(() => _release = rel);
      } else {
        setState(() {
          _upToDate = true;
          _updateMsg = 'Brewlog $info.version sudah versi terbaru.';
        });
      }
    } catch (e) {
      if (mounted) setState(() => _updateMsg = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _downloadAndInstall() async {
    final rel = _release;
    if (rel == null || _progress != null) return;
    setState(() {
      _progress = 0;
      _updateMsg = null;
    });
    try {
      final path = await Updater.download(rel, (received, total) {
        if (!mounted || total == null || total <= 0) return;
        setState(() => _progress = received / total);
      });
      if (!mounted) return;
      setState(() {
        _progress = null;
        _readyPath = path;
      });
      await _install();
    } catch (e) {
      if (mounted) {
        setState(() {
          _progress = null;
          _updateMsg = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  Future<void> _install() async {
    final path = _readyPath;
    if (path == null || _installing) return;
    setState(() => _installing = true);
    try {
      final ok = await Updater.install(path);
      if (!mounted) return;
      setState(() {
        _updateMsg = ok
            ? 'Installer dibuka. Ikuti langkah di layar untuk memasang versi ${_release?.version ?? ''}.'
            : 'Izinkan "Install unknown apps" untuk Brewlog, lalu ketuk Pasang lagi.';
      });
    } catch (e) {
      if (mounted) setState(() => _updateMsg = 'Gagal membuka installer: $e');
    } finally {
      if (mounted) setState(() => _installing = false);
    }
  }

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

    final versionLabel = _pkg == null ? 'Versi aplikasi' : 'Versi ${_pkg!.version} (${_pkg!.buildNumber})';

    final updateRows = <Widget>[
      row(versionLabel, Updater.inAppInstall ? 'Pembaruan dipasang langsung dari aplikasi' : 'Pembaruan tersedia di halaman rilis', Icon(Icons.system_update_alt_rounded, size: 18, color: c.muted)),
      if (_progress != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: _progress, minHeight: 6, backgroundColor: c.surfaceMuted, valueColor: AlwaysStoppedAnimation(c.primary)),
            ),
            const SizedBox(height: 6),
            Text('Mengunduh ${((_progress ?? 0) * 100).round()}%', style: TextStyle(fontSize: 11.5, color: c.muted)),
          ]),
        ),
      if (_release != null && _progress == null)
        row(
          'Versi ${_release!.version} tersedia',
          _readyPath != null ? 'APK sudah diunduh, siap dipasang' : 'Sekitar 60 MB, checksum diverifikasi sebelum dipasang',
          Btn(
            label: _installing ? 'Membuka...' : (_readyPath != null ? 'Pasang' : 'Unduh & pasang'),
            small: true,
            icon: _readyPath != null ? Icons.install_mobile_rounded : Icons.download_rounded,
            onTap: _installing ? null : (_readyPath != null ? _install : _downloadAndInstall),
          ),
        )
      else if (!_upToDate)
        row(
          _checking ? 'Memeriksa pembaruan...' : 'Periksa pembaruan',
          null,
          _checking
              ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: c.primary))
              : Icon(Icons.refresh_rounded, size: 18, color: c.muted),
          onTap: _checking ? null : _checkUpdate,
        ),
      if (_updateMsg != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(_upToDate ? Icons.check_circle_rounded : Icons.info_outline_rounded, size: 15, color: _upToDate ? c.primary : c.muted),
            const SizedBox(width: 8),
            Expanded(child: Text(_updateMsg!, style: TextStyle(fontSize: 11.5, height: 1.4, color: c.muted))),
          ]),
        ),
    ];

    return ScreenScaffold(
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
        group('PEMBARUAN', updateRows),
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
          row('Backup data', 'Salin semua data sebagai JSON ke clipboard', Icon(Icons.backup_outlined, size: 18, color: c.muted), onTap: () => _exportBackup(context, store)),
          row('Pulihkan dari backup', 'Tempel JSON backup untuk mengganti data di perangkat ini', Icon(Icons.restore_rounded, size: 18, color: c.muted), onTap: () => _importBackup(context, store)),
          row('Export coffee journal', 'Copy as CSV to clipboard', Icon(Icons.chevron_right_rounded, size: 18, color: c.muted), onTap: () => _exportCsv(context, store)),
          row('About Brewlog', 'Version ${_pkg?.version ?? '1.0.1'}', Icon(Icons.chevron_right_rounded, size: 18, color: c.muted), onTap: () => _about(context)),
        ]),
        const SizedBox(height: 24),
        Center(child: Text('Brewlog ${_pkg?.version ?? ''} · Made for slower mornings.', style: TextStyle(fontSize: 11, color: c.muted))),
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

  Future<void> _exportBackup(BuildContext context, AppStore store) async {
    await Clipboard.setData(ClipboardData(text: store.exportBackup()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Backup disalin (${store.entries.length} entri, ${store.beans.length} kopi)'),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Future<void> _importBackup(BuildContext context, AppStore store) async {
    final ctrl = TextEditingController();
    String? message;
    await showSheet(context, (ctx) {
      return StatefulBuilder(builder: (ctx, setSheetState) {
        final c = ctx.c;
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Eyebrow('BACKUP'),
          const SizedBox(height: 6),
          Text('Pulihkan dari backup', style: Theme.of(ctx).textTheme.headlineMedium),
          const SizedBox(height: 10),
          Text('Tempel JSON hasil "Backup data". Data di perangkat ini akan diganti, salinan sebelumnya disimpan otomatis.', style: TextStyle(fontSize: 12.5, height: 1.4, color: c.muted)),
          const SizedBox(height: 14),
          AppTextField(controller: ctrl, hint: '{ "schemaVersion": 2, ... }', maxLines: 6),
          if (message != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(message!, style: TextStyle(fontSize: 12, color: c.danger))),
          const SizedBox(height: 16),
          Btn(label: 'Pulihkan', block: true, icon: Icons.restore_rounded, onTap: () {
            try {
              final count = store.importBackup(ctrl.text);
              Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Data dipulihkan: $count entri'), behavior: SnackBarBehavior.floating));
              }
            } on FormatException catch (e) {
              setSheetState(() => message = e.message);
            }
          }),
        ]);
      });
    });
    ctrl.dispose();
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
        Text('Brewlog ${_pkg?.version ?? ''}', style: Theme.of(ctx).textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text('A quiet coffee journal. Log brews and café cups, track your beans, see what coffee costs. Your coffee data stays on this device.', style: TextStyle(fontSize: 13, height: 1.45, color: c.muted)),
        const SizedBox(height: 12),
        Text('Made for slower mornings.', style: TextStyle(fontSize: 12, color: c.muted)),
      ]);
    });
  }
}
