import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/api.dart';
import '../services/real_api.dart';
import '../state.dart';
import '../theme.dart';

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

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _main() async {
    final api = ref.read(apiProvider);
    ref.read(roleProvider.notifier).state = role;
    if (api is! RealApi) {
      context.go(role == 'host' ? '/host' : '/user');
      return;
    }
    setState(() => busy = true);
    try {
      if (!sent) {
        devOtp = await api.sendOtp(phone.text);
        setState(() => sent = true);
      } else {
        final r = await api.verifyOtp(phone: phone.text, otp: otp.text, role: role, name: name.text, languages: langs.toList());
        ref.read(onlineProvider.notifier).state = false;
        if (mounted) context.go(r == 'host' ? '/host' : '/user');
      }
    } on ApiError catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = is18 && phone.text.length == 10 && (!sent || otp.text.length >= 4);
    return Scaffold(
      body: LouderBg(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 30),
            const Text('Louder', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 26),
            const Text('Welcome', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Sign in with your phone number', style: TextStyle(color: C.muted)),
            const SizedBox(height: 22),
            Row(children: [
              FilterPill(label: 'I want to talk', on: role == 'user', onTap: () => setState(() => role = 'user')),
              FilterPill(label: 'I am a host', on: role == 'host', onTap: () => setState(() => role = 'host')),
            ]),
            const SizedBox(height: 16),
            TextField(
              controller: phone,
              enabled: !sent,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: InputDecoration(
                prefixText: '+91  ',
                labelText: 'Phone number',
                counterText: '',
                filled: true,
                fillColor: Colors.white.withOpacity(.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
            if (sent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: name,
                decoration: InputDecoration(
                  labelText: role == 'host' ? 'Your display name' : 'Your name (optional)',
                  filled: true,
                  fillColor: Colors.white.withOpacity(.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: otp,
                onChanged: (_) => setState(() {}),
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: 'OTP',
                  helperText: devOtp == null ? null : 'Test mode OTP: $devOtp',
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white.withOpacity(.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
              if (role == 'host') ...[
                const SizedBox(height: 14),
                const Text('Languages you speak', style: TextStyle(color: C.muted, fontSize: 12)),
                const SizedBox(height: 8),
                Row(children: [
                  for (final l in const ['Tamil', 'English', 'Hindi'])
                    FilterPill(
                      label: l,
                      on: langs.contains(l),
                      onTap: () => setState(() {
                        if (langs.contains(l)) {
                          if (langs.length > 1) langs.remove(l);
                        } else {
                          langs.add(l);
                        }
                      }),
                    ),
                ]),
              ],
            ],
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: is18,
              onChanged: (v) => setState(() => is18 = v ?? false),
              title: const Text('I am 18 years or older', style: TextStyle(fontSize: 13)),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: C.green, foregroundColor: C.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                onPressed: ready && !busy ? _main : null,
                child: busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: C.ink))
                    : Text(sent ? 'Verify and continue' : (ref.read(apiProvider) is RealApi ? 'Send OTP' : 'Continue'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
