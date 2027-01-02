import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// First-run profile prompt: shown whenever the store has no name or email yet.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final TextEditingController nameCtrl;
  late final TextEditingController emailCtrl;
  String? error;

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    final settings = StoreScope.read(context).settings;
    nameCtrl = TextEditingController(text: settings.name);
    emailCtrl = TextEditingController(text: settings.email);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    super.dispose();
  }

  String get _name => nameCtrl.text.trim();
  String get _email => emailCtrl.text.trim();
  bool get _nameOk => _name.isNotEmpty;
  bool get _emailOk => _emailRe.hasMatch(_email);

  void _submit() {
    if (!_nameOk || !_emailOk) {
      setState(() => error = 'Enter your name and a valid email to continue.');
      return;
    }
    StoreScope.read(context).updateSettings((s) {
      s.name = _name;
      s.email = _email;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final canSubmit = _nameOk && _emailOk;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: c.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.coffee_rounded,
                      size: 26,
                      color: c.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Eyebrow('WELCOME TO BREWLOG', green: true),
                  const SizedBox(height: 6),
                  Text(
                    'First, a little about you.',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tell us your name and email so Brewlog can personalise your coffee journal. It stays on this device — no account, no cloud.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: c.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          label: 'Name',
                          controller: nameCtrl,
                          hint: 'Your name',
                          onChanged: (_) => setState(() => error = null),
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          label: 'Email',
                          controller: emailCtrl,
                          hint: 'you@example.com',
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) => setState(() => error = null),
                        ),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              error!,
                              style: TextStyle(fontSize: 12, color: c.danger),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Btn(
                    label: 'Continue',
                    block: true,
                    icon: Icons.arrow_forward_rounded,
                    onTap: canSubmit ? _submit : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'You can change this later in Settings.',
                    style: TextStyle(fontSize: 11.5, color: c.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
