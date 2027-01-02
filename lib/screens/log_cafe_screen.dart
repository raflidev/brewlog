import 'package:material_ui/material_ui.dart';
import '../fmt.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/photo_picker.dart';
import 'shell.dart';

class LogCafeScreen extends StatefulWidget {
  const LogCafeScreen({super.key});
  @override
  State<LogCafeScreen> createState() => _LogCafeScreenState();
}

class _LogCafeScreenState extends State<LogCafeScreen> {
  String name = 'Iced Latte';
  late TextEditingController priceCtrl, nameCtrl, cafeCtrl, locCtrl, notesCtrl;
  int qty = 1;
  double rating = 4.5;
  DateTime when = DateTime.now();
  String image = 'assets/img/iced-latte.jpg';

  @override
  void initState() {
    super.initState();
    priceCtrl = TextEditingController(text: '25000');
    nameCtrl = TextEditingController(text: name);
    cafeCtrl = TextEditingController(text: 'Kopi Tuku');
    locCtrl = TextEditingController(text: 'Cikini, Jakarta');
    notesCtrl = TextEditingController(text: 'Bright espresso, silky milk, a clean caramel finish.');
  }

  @override
  void dispose() {
    priceCtrl.dispose();
    nameCtrl.dispose();
    cafeCtrl.dispose();
    locCtrl.dispose();
    notesCtrl.dispose();
    super.dispose();
  }

  double get price => double.tryParse(priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> _choosePhoto() async {
    final picked = await pickPhoto(context, title: 'Edit photo');
    if (picked != null && mounted) setState(() => image = picked);
  }

  void save() {
    if (nameCtrl.text.trim().isEmpty) return;
    StoreScope.read(context).addEntry(Entry(
      id: '',
      kind: 'cafe',
      title: nameCtrl.text.trim(),
      cafe: cafeCtrl.text.trim().isEmpty ? 'Café' : cafeCtrl.text.trim(),
      location: locCtrl.text.trim(),
      qty: qty,
      price: price,
      rating: rating,
      notes: notesCtrl.text.trim(),
      at: when,
      image: image,
    ));
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ScreenScaffold(
      bottomPad: 140,
      header: const TopBar(title: 'Log café coffee'),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 4),
        GestureDetector(
          onTap: _choosePhoto,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(children: [
              NetworkOrAssetImage(image, width: double.infinity, height: 220),
              Positioned(
                right: 12,
                bottom: 12,
                child: InkWell(
                  onTap: _choosePhoto,
                  child: Pill('Edit photo', tone: PillTone.glass, leading: const Icon(Icons.add_a_photo_outlined, size: 13, color: Color(0xFF1B1F1C))),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Eyebrow('PRICE'),
              Text(rp(price), style: TextStyle(fontFamily: kUi, fontSize: 30, fontWeight: FontWeight.w600, letterSpacing: -0.5, color: c.espresso)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Eyebrow('DRINK'),
            Text(nameCtrl.text.isEmpty ? '—' : nameCtrl.text, style: TextStyle(fontFamily: kUi, fontSize: 15, fontWeight: FontWeight.w600, color: c.espresso)),
          ]),
        ]),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: AppTextField(label: 'Price', controller: priceCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
          const SizedBox(width: 12),
          Expanded(child: AppTextField(label: 'Drink name', controller: nameCtrl, onChanged: (_) => setState(() {}))),
        ]),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Eyebrow('QUANTITY'),
              const SizedBox(height: 6),
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
                child: Align(alignment: Alignment.centerLeft, child: StepperRow(value: qty, min: 1, max: 10, format: (v) => '$v cup${v > 1 ? 's' : ''}', onChanged: (v) => setState(() => qty = v))),
              ),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(child: _tapField(context, 'DATE', dateLabel(when), () async {
            final d = await showDatePicker(context: context, initialDate: when, firstDate: DateTime(2020), lastDate: DateTime(2100));
            if (d != null) setState(() => when = DateTime(d.year, d.month, d.day, when.hour, when.minute));
          })),
        ]),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _tapField(context, 'TIME', timeLabel(when), () async {
            final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: when.hour, minute: when.minute));
            if (t != null) setState(() => when = DateTime(when.year, when.month, when.day, t.hour, t.minute));
          })),
          const SizedBox(width: 12),
          Expanded(child: AppTextField(label: 'Café name', controller: cafeCtrl)),
        ]),
        const SizedBox(height: 12),
        AppTextField(label: 'Location (optional)', controller: locCtrl),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Eyebrow('YOUR RATING'),
            Text('${rating.toStringAsFixed(1)} / 5', style: TextStyle(fontFamily: kUi, fontSize: 16, fontWeight: FontWeight.w600, color: c.espresso)),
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
        AppTextField(label: 'Tasting notes', controller: notesCtrl, maxLines: 2),
        const SizedBox(height: 20),
        Btn(label: 'Save to journal · ${rp(price * qty)}', block: true, onTap: save),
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
