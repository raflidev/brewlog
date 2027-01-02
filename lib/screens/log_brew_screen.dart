import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/photo_gallery.dart';
import 'shell.dart';
import 'add_bean_screen.dart';

void openLogBrew(BuildContext context, [String? beanId]) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => LogBrewScreen(beanId: beanId)));
}

class LogBrewScreen extends StatefulWidget {
  final String? beanId;
  const LogBrewScreen({super.key, this.beanId});
  @override
  State<LogBrewScreen> createState() => _LogBrewScreenState();
}

class _LogBrewScreenState extends State<LogBrewScreen> {
  Bean? bean;
  String method = 'V60';
  int dose = 10, water = 160, temp = 92;
  String grind = 'Medium-fine';
  String time = '2:30';
  late TextEditingController notes;
  double rating = 4.5;
  bool fav = false;
  String extra = 'No extras';
  List<String> photos = [];
  late DateTime when;
  late TextEditingController timeCtrl;
  bool touchedDose = false;

  @override
  void initState() {
    super.initState();
    final store = StoreScope.read(context);
    final active = store.beans.where((b) => !b.archived).toList();
    final picked = store.beans.where((b) => b.id == widget.beanId).firstOrNull ?? (active.isNotEmpty ? active.first : store.beans.firstOrNull);
    bean = picked;
    if (picked != null) {
      dose = picked.doseG;
      water = picked.doseG * 16;
    }
    notes = TextEditingController(text: 'Dark cocoa, plum, silky body');
    when = DateTime.now();
    timeCtrl = TextEditingController(text: '2:30');
  }

  @override
  void dispose() {
    notes.dispose();
    timeCtrl.dispose();
    super.dispose();
  }

  double get extraAdd => kExtras.firstWhere((e) => e.$1 == extra, orElse: () => ('No extras', 0)).$2.toDouble();
  double get cost => (bean?.costPerCup ?? 0).roundToDouble() + extraAdd;
  String get ratio => '1:${dose > 0 ? (water / dose).round() : 0}';

  Future<void> pickBean() async {
    final store = StoreScope.read(context);
    final active = store.beans.where((b) => !b.archived).toList();
    final picked = await showSheet<String>(context, (ctx) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Choose a bean', style: Theme.of(ctx).textTheme.headlineMedium),
        const SizedBox(height: 16),
        for (final b in active)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: EntryRow(
              entry: Entry(id: '', kind: 'brew', title: b.name, price: b.costPerCup, rating: b.rating ?? 4.5, at: DateTime.now(), image: b.image, method: '${b.roastery} · ${b.remainingG.round()} g left'),
              onTap: () => Navigator.pop(ctx, b.id),
            ),
          ),
      ]);
    });
    if (picked != null) {
      final b = store.beans.firstWhere((x) => x.id == picked);
      setState(() {
        bean = b;
        if (!touchedDose) {
          dose = b.doseG;
          water = b.doseG * 16;
        }
      });
    }
  }

  void save() {
    final store = StoreScope.read(context);
    final b = bean;
    if (b == null) return;
    final e = Entry(
      id: '',
      kind: 'brew',
      title: b.name,
      beanId: b.id,
      method: method,
      doseG: dose,
      waterMl: water,
      tempC: temp,
      time: time,
      grind: grind,
      ratio: ratio,
      price: cost,
      rating: rating,
      notes: notes.text,
      at: when,
      image: 'assets/img/brew-gayo.jpg',
      favorite: fav,
      extras: extra == 'No extras' ? [] : [extra],
      photos: photos,
    );
    store.addEntry(e);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final b = bean;
    if (b == null) {
      return ScreenScaffold(
        header: const TopBar(title: 'Log a brew'),
        content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 24),
          CardBox(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            child: Column(children: [
              Icon(Icons.coffee_outlined, size: 28, color: c.muted),
              const SizedBox(height: 10),
              Text('No beans yet', style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
              const SizedBox(height: 4),
              Text('Add a bag of coffee beans before logging a brew.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: c.muted)),
              const SizedBox(height: 16),
              Btn(label: 'Add coffee beans', block: true, icon: Icons.add_rounded, onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AddBeanScreen()))),
            ]),
          ),
        ]),
      );
    }
    final tooMuch = dose > b.remainingG;
    return ScreenScaffold(
      bottomPad: 140,
      header: const TopBar(title: 'Log a brew'),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 4),
        CardBox(
          onTap: pickBean,
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            NetworkOrAssetImage(b.image, width: 54, height: 54, radius: BorderRadius.circular(14)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b.name, style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
                Text('${b.roastery} · ${b.remainingG.round()} g left', style: TextStyle(fontSize: 11.5, color: c.muted)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(rp(b.costPerCup), style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
              Text('per brew', style: TextStyle(fontSize: 11, color: c.muted)),
            ]),
            const SizedBox(width: 6),
            Icon(Icons.expand_more_rounded, size: 16, color: c.muted),
          ]),
        ),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Brew method', style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
          Text('${kMethods.length} methods · ratio auto', style: TextStyle(fontSize: 11, color: c.muted)),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final m in kMethods) ChipPill(m, selected: m == method, onTap: () => setState(() => method = m))]),
        const SizedBox(height: 16),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Eyebrow('RECIPE'),
              Pill('1 serving'),
            ]),
            const SizedBox(height: 12),
            _row(context, 'DOSE', StepperRow(value: dose, min: 1, max: 60, format: (v) => '$v g', onChanged: (v) => setState(() { touchedDose = true; dose = v; }))),
            _row(context, 'WATER', StepperRow(value: water, min: 20, max: 900, step: 10, format: (v) => '$v ml', onChanged: (v) => setState(() => water = v))),
            _row(context, 'TEMP', StepperRow(value: temp, min: 70, max: 100, format: (v) => '$v°C', onChanged: (v) => setState(() => temp = v))),
            _row(context, 'RATIO', Text(ratio, style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso))),
            _row(context, 'GRIND', DropdownButtonHideUnderline(child: DropdownButton<String>(value: grind, isDense: true, style: TextStyle(fontFamily: kUi, fontSize: 13, fontWeight: FontWeight.w600, color: c.espresso), items: ['Fine', 'Medium-fine', 'Medium', 'Coarse'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) => setState(() => grind = v!)))),
            _row(context, 'TIME', SizedBox(width: 90, child: AppTextField(controller: timeCtrl, onChanged: (v) => time = v))),
          ]),
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'Tasting notes', controller: notes, maxLines: 2),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Photos', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
          Text('Optional · add now or later', style: TextStyle(fontSize: 11, color: c.muted)),
        ]),
        const SizedBox(height: 8),
        PhotoGalleryEditor(
          photos: photos,
          onChanged: (v) => setState(() => photos = v),
          emptyText: 'No photos yet. You can also add them after saving.',
        ),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Eyebrow('Your rating'),
            Text(rating.toStringAsFixed(1), style: TextStyle(fontFamily: kUi, fontSize: 16, fontWeight: FontWeight.w600, color: c.espresso)),
          ]),
          Row(children: [
            for (var i = 1; i <= 5; i++)
              GestureDetector(
                onTap: () => setState(() => rating = rating == i ? i - 0.5 : i.toDouble()),
                child: Padding(padding: const EdgeInsets.all(2), child: Icon(i <= rating ? Icons.star_rounded : Icons.star_border_rounded, size: 25, color: c.star)),
              ),
          ]),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Save as favorite recipe', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
          BrewSwitch(value: fav, onChanged: (v) => setState(() => fav = v)),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Extras', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
          Text('Optional · added to brew cost', style: TextStyle(fontSize: 11, color: c.muted)),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final x in kExtras) ChipPill(x.$2 > 0 ? '${x.$1} +${rp(x.$2)}' : x.$1, selected: extra == x.$1, onTap: () => setState(() => extra = x.$1))]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _tapField(context, 'DATE', dateLabel(when), () async {
            final d = await showDatePicker(context: context, initialDate: when, firstDate: DateTime(2020), lastDate: DateTime(2100));
            if (d != null) setState(() => when = DateTime(d.year, d.month, d.day, when.hour, when.minute));
          })),
          const SizedBox(width: 12),
          Expanded(child: _tapField(context, 'TIME', timeLabel(when), () async {
            final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: when.hour, minute: when.minute));
            if (t != null) setState(() => when = DateTime(when.year, when.month, when.day, t.hour, t.minute));
          })),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Estimated brew cost', style: TextStyle(fontFamily: kUi, fontSize: 13.5, fontWeight: FontWeight.w600, color: c.espresso)),
            Text(extraAdd > 0 ? 'beans only + extras' : 'beans only', style: TextStyle(fontSize: 11, color: c.muted)),
          ]),
          Text(rp(cost), style: TextStyle(fontFamily: kUi, fontSize: 18, fontWeight: FontWeight.w700, color: c.espresso)),
        ]),
        if (tooMuch) Padding(padding: const EdgeInsets.only(top: 6), child: Text('Not enough beans — ${b.remainingG.round()} g left, dose is $dose g.', style: TextStyle(fontSize: 11, color: c.danger))),
        const SizedBox(height: 12),
        Btn(label: 'Save brew · ${rp(cost)}', block: true, onTap: tooMuch ? null : save),
      ]),
    );
  }

  Widget _row(BuildContext context, String label, Widget trailing) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(fontFamily: kUi, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 1.1, color: c.muted)),
        trailing,
      ]),
    );
  }

  Widget _tapField(BuildContext context, String label, String value, VoidCallback onTap) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Eyebrow(label),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
          child: Text(value, style: TextStyle(fontFamily: kUi, fontSize: 14, color: c.espresso)),
        ),
      ]),
    );
  }
}
