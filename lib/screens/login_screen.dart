import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
  bool is18 = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: LouderBg(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 36),
                Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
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
                const SizedBox(height: 34),
                const Text('Welcome', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Sign in with your phone number', style: TextStyle(color: C.muted)),
                const SizedBox(height: 26),
                Row(children: [
                  FilterPill(label: 'I want to talk', on: role == 'user', onTap: () => setState(() => role = 'user')),
                  FilterPill(label: 'I am a host', on: role == 'host', onTap: () => setState(() => role = 'host')),
                ]),
                const SizedBox(height: 18),
                TextField(
                  controller: phone,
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
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: is18,
                  onChanged: (v) => setState(() => is18 = v ?? false),
                  title: const Text('I am 18 years or older', style: TextStyle(fontSize: 13)),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: C.green, foregroundColor: C.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                    onPressed: is18 && phone.text.length == 10
                        ? () {
                            ref.read(roleProvider.notifier).state = role;
                            context.go(role == 'host' ? '/host' : '/user');
                          }
                        : null,
                    child: const Text('Continue', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
}
