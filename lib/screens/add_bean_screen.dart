import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/photo_picker.dart';
import 'shell.dart';

class AddBeanScreen extends StatefulWidget {
  const AddBeanScreen({super.key});
  @override
  State<AddBeanScreen> createState() => _AddBeanScreenState();
}

class _AddBeanScreenState extends State<AddBeanScreen> {
  final nameCtrl = TextEditingController(text: 'Gayo Natural');
  final roasteryCtrl = TextEditingController(text: 'Sagara Roastery');
  final originCtrl = TextEditingController(text: 'Kerinci, Indonesia');
  final priceCtrl = TextEditingController(text: '105000');
  final weightCtrl = TextEditingController(text: '100');
  final doseCtrl = TextEditingController(text: '10');
  final notesCtrl = TextEditingController(text: 'Brown sugar, cinnamon, ripe pear');
  String roast = 'Medium';
  String process = 'Honey';
  String image = 'assets/img/kerinci.jpg';
  DateTime purchased = DateTime.now(), roasted = DateTime.now();

  double get price => double.tryParse(priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  int get weight => int.tryParse(weightCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  int get dose => int.tryParse(doseCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  @override
  void dispose() {
    for (final c in [nameCtrl, roasteryCtrl, originCtrl, priceCtrl, weightCtrl, doseCtrl, notesCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final picked = await pickPhoto(context, title: 'Packaging photo');
    if (picked != null && mounted) setState(() => image = picked);
  }

  void save() {
    if (nameCtrl.text.trim().isEmpty) return;
    final store = StoreScope.read(context);
    store.addBean(Bean(
      id: '',
      name: nameCtrl.text.trim(),
      roastery: roasteryCtrl.text.trim().isEmpty ? '—' : roasteryCtrl.text.trim(),
      origin: originCtrl.text.trim().isEmpty ? '—' : originCtrl.text.trim(),
      roast: roast,
      process: process,
      price: price,
      weightG: weight,
      doseG: dose == 0 ? 10 : dose,
      purchased: '${purchased.year}-${pad2(purchased.month)}-${pad2(purchased.day)}',
      roasted: '${roasted.year}-${pad2(roasted.month)}-${pad2(roasted.day)}',
      notes: notesCtrl.text.trim(),
      image: image,
      remainingG: weight.toDouble(),
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final perGram = weight > 0 ? price / weight : 0.0;
    final perBrew = perGram * dose;
    final servings = dose > 0 ? weight ~/ dose : 0;
    return ScreenScaffold(
      bottomPad: 140,
      header: const TopBar(title: 'Add coffee beans'),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 4),
        InkWell(
          onTap: _choosePhoto,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: c.border)),
            child: Row(children: [
              NetworkOrAssetImage(image, width: 78, height: 78, radius: BorderRadius.circular(16)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Packaging photo', style: TextStyle(fontFamily: kUi, fontSize: 14, fontWeight: FontWeight.w600, color: c.espresso)),
                  Text('Tap to change · gallery or camera', style: TextStyle(fontSize: 11.5, color: c.muted)),
                ]),
              ),
              RoundIconButton(icon: Icons.add_photo_alternate_outlined, size: 34, label: 'Change photo', onTap: _choosePhoto),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'Coffee name', controller: nameCtrl),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: AppTextField(label: 'Roastery', controller: roasteryCtrl)),
          const SizedBox(width: 12),
          Expanded(child: AppTextField(label: 'Origin', controller: originCtrl)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _dropdown('Roast level', roast, kRoasts, (v) => setState(() => roast = v))),
          const SizedBox(width: 12),
          Expanded(child: _dropdown('Processing', process, kProcesses, (v) => setState(() => process = v))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: AppTextField(label: 'Purchase price', controller: priceCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
          const SizedBox(width: 12),
          Expanded(child: AppTextField(label: 'Package weight (g)', controller: weightCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: AppTextField(label: 'Default dose (g)', controller: doseCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
          const SizedBox(width: 12),
          Expanded(child: _dateField('Purchase date', purchased, (d) => setState(() => purchased = d))),
        ]),
        const SizedBox(height: 12),
        _dateField('Roast date', roasted, (d) => setState(() => roasted = d)),
        const SizedBox(height: 12),
        AppTextField(label: 'Tasting notes', controller: notesCtrl, maxLines: 2),
        const SizedBox(height: 16),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Eyebrow('AUTOMATIC COST PREVIEW'),
              Pill('Updates live', tone: PillTone.green),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _kv('Cost per gram', rp(perGram))),
              Expanded(child: _kv('Cost per brew', rp(perBrew))),
              Expanded(child: _kv('Total servings', '$servings cups')),
            ]),
          ]),
        ),
        const SizedBox(height: 20),
        Btn(label: 'Add to inventory', block: true, onTap: nameCtrl.text.trim().isEmpty ? null : save),
      ]),
    );
  }

  Widget _dropdown(String label, String value, List<String> options, ValueChanged<String> onChanged) {
    final c = context.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Eyebrow(label.toUpperCase()),
      const SizedBox(height: 6),
      Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            style: TextStyle(fontFamily: kUi, fontSize: 14, color: c.espresso),
            icon: Icon(Icons.expand_more_rounded, color: c.muted, size: 18),
            items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
            onChanged: (v) => onChanged(v!),
          ),
        ),
      ),
    ]);
  }

  Widget _dateField(String label, DateTime value, ValueChanged<DateTime> onChanged) {
    final c = context.c;
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(context: context, initialDate: value, firstDate: DateTime(2020), lastDate: DateTime(2100));
        if (d != null) onChanged(d);
      },
      borderRadius: BorderRadius.circular(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Eyebrow(label.toUpperCase()),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
          child: Text(dateLabel(value), style: TextStyle(fontFamily: kUi, fontSize: 14, color: c.espresso)),
        ),
      ]),
    );
  }

  Widget _kv(String label, String value) {
    final c = context.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 11.5, color: c.muted)),
      const SizedBox(height: 3),
      Text(value, style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
    ]);
  }
}
