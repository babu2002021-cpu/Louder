import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/api.dart';
import '../services/real_api.dart';
import '../state.dart';
import '../theme.dart';

const _terms = 'Louder is a voice and video conversation app for adults (18+).\n\n'
    '1. You must be 18 or older. Do not give a false age.\n'
    '2. Hosts must complete identity verification before going online.\n'
    '3. Coins are used for calls. Coins are not refundable once used for a call.\n'
    '4. Be respectful. No harassment, nudity, sexual requests or pressure for money.\n'
    '5. We may suspend accounts that break these rules.\n\n'
    'These terms are a draft and will be updated before public launch.';

const _privacy = 'What we collect: phone number, name, date of birth, language, and for hosts an ID photo, selfie and a short voice recording.\n\n'
    'Why: to log you in, check age, verify hosts, connect calls and process payments.\n\n'
    'Who we share with: Agora (call connection), Razorpay (payments), Firebase (notifications), our hosting provider. We do not sell your data.\n\n'
    'Retention: ID photos and voice recordings are deleted 30 days after review.\n\n'
    'Your choices: you can delete your account from Profile. Payment records are kept as the law requires.\n\n'
    'This policy is a draft and will be updated before public launch.';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  String role = 'user';
  final phone = TextEditingController();
  final otp = TextEditingController();
  final name = TextEditingController();
  final Set<String> langs = {'Tamil'};
  bool is18 = false, sent = false, busy = false;
  String? devOtp;
  String? error;

  void _setError(String m) {
    if (mounted) setState(() => error = m);
  }

  Future<void> _main() async {
    final api = ref.read(apiProvider);
    ref.read(roleProvider.notifier).state = role;
    if (api is! RealApi) {
      context.go(role == 'host' ? '/host' : '/user');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (!sent) {
        devOtp = await api.sendOtp(phone.text);
        if (mounted) setState(() => sent = true);
      } else {
        final r = await api.verifyOtp(
          phone: phone.text,
          otp: otp.text,
          role: role,
          name: name.text,
          languages: langs.toList(),
        );
        ref.read(onlineProvider.notifier).state = false;
        if (mounted) context.go(r == 'host' ? '/host' : '/user');
      }
    } on ApiError catch (e) {
      _setError(e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _doc(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: const Color(0xFF0B1450),
        title: Text(title),
        content: SingleChildScrollView(child: Text(body, style: const TextStyle(fontSize: 13, height: 1.5))),
        actions: [TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('OK'))],
      ),
    );
  }

  Widget _roleCard(String value, IconData icon, String title, String sub) {
    final on = role == value;
    final color = value == 'host' ? C.green : C.blue;
    return Expanded(
      child: GestureDetector(
        onTap: sent ? null : () => setState(() => role = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: on ? LinearGradient(colors: [color, color.withOpacity(.6)]) : null,
            color: on ? null : Colors.white.withOpacity(.05),
            border: Border.all(color: on ? Colors.transparent : Colors.white.withOpacity(.12)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: on ? Colors.white : C.muted, size: 26),
            const SizedBox(height: 10),
            Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: on ? Colors.white : Colors.white70)),
            const SizedBox(height: 2),
            Text(sub, style: TextStyle(fontSize: 11, color: on ? Colors.white70 : C.muted)),
          ]),
        ),
      ),
    );
  }

  InputDecoration _field(String label, {String? hint, String? prefix}) => InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefix,
        counterText: '',
        filled: true,
        fillColor: Colors.white.withOpacity(.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    final ready = is18 && phone.text.length == 10 && (!sent || otp.text.length >= 4);
    final color = role == 'host' ? C.green : C.blue;
    return Scaffold(
      body: LouderBg(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
            Row(children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (final h in const [8.0, 13.0, 18.0, 24.0]) ...[
                    Container(width: 5, height: h, decoration: BoxDecoration(color: h == 24 ? C.green : C.blue, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 3),
                  ]
                ]),
              ),
              const SizedBox(width: 12),
              const Text('Louder', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 26),
            const Text('Welcome', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Real conversations with real people', style: TextStyle(color: C.muted)),
            const SizedBox(height: 22),
            Row(children: [
              _roleCard('user', Icons.headphones_rounded, 'I want to talk', 'Call verified hosts'),
              const SizedBox(width: 12),
              _roleCard('host', Icons.mic_rounded, 'I am a host', 'Earn by talking'),
            ]),
            const SizedBox(height: 18),
            Glass(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextField(
                  controller: phone,
                  enabled: !sent,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: _field('Mobile number', prefix: '+91  '),
                ),
                if (sent) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: name,
                    decoration: _field(role == 'host' ? 'Your display name' : 'Your name (optional)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: otp,
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, letterSpacing: 10, fontWeight: FontWeight.w700),
                    decoration: _field('OTP', hint: devOtp == null ? null : 'Test OTP: $devOtp'),
                  ),
                  if (role == 'host') ...[
                    const SizedBox(height: 14),
                    const Text('Languages you speak', style: TextStyle(color: C.muted, fontSize: 12)),
                    const SizedBox(height: 8),
                    Wrap(children: [
                      for (final l in const ['Tamil', 'English', 'Hindi', 'Telugu', 'Malayalam', 'Kannada'])
                        FilterPill(
                          label: l,
                          on: langs.contains(l),
                          onTap: () => setState(() {
                            if (langs.contains(l)) {
                              if (langs.length > 1) langs.remove(l);
                            } else if (langs.length < 3) {
                              langs.add(l);
                            }
                          }),
                        ),
                    ]),
                  ],
                ],
              ]),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: C.red.withOpacity(.15), borderRadius: BorderRadius.circular(14), border: Border.all(color: C.red.withOpacity(.4))),
                child: Row(children: [
                  const Icon(Icons.error_outline_rounded, color: C.red, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(error!, style: const TextStyle(fontSize: 12, color: Colors.white))),
                ]),
              ),
            ],
            const SizedBox(height: 10),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: color,
              value: is18,
              onChanged: (v) => setState(() => is18 = v ?? false),
              title: const Text('I am 18 years or older', style: TextStyle(fontSize: 13)),
            ),
            SizedBox(
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: role == 'host' ? C.ink : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: ready && !busy ? _main : null,
                child: busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(sent ? 'Verify and continue' : 'Send OTP', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(alignment: WrapAlignment.center, children: [
              const Text('By continuing you accept our ', style: TextStyle(fontSize: 11, color: C.muted)),
              GestureDetector(
                onTap: () => _doc('Terms & Conditions', _terms),
                child: const Text('Terms', style: TextStyle(fontSize: 11, color: C.mint, decoration: TextDecoration.underline)),
              ),
              const Text(' and ', style: TextStyle(fontSize: 11, color: C.muted)),
              GestureDetector(
                onTap: () => _doc('Privacy Policy', _privacy),
                child: const Text('Privacy Policy', style: TextStyle(fontSize: 11, color: C.mint, decoration: TextDecoration.underline)),
              ),
              const Text('.', style: TextStyle(fontSize: 11, color: C.muted)),
            ]),
          ]),
        ),
      ),
    );
  }
}
