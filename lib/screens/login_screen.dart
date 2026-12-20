import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String role = 'user';
  final phone = TextEditingController();
  bool is18 = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 40),
              const Text('Welcome to Louder', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Sign in with your phone number', style: TextStyle(color: C.muted)),
              const SizedBox(height: 28),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'user', label: Text('I want to talk')),
                  ButtonSegment(value: 'host', label: Text('I am a host')),
                ],
                selected: {role},
                onSelectionChanged: (s) => setState(() => role = s.first),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: phone, keyboardType: TextInputType.phone, maxLength: 10,
                decoration: InputDecoration(
                  prefixText: '+91  ', labelText: 'Phone number', counterText: '',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero, value: is18,
                onChanged: (v) => setState(() => is18 = v ?? false),
                title: const Text('I am 18 years or older', style: TextStyle(fontSize: 13)),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity, height: 52,
                child: FilledButton(
                  onPressed: is18 && phone.text.length == 10
                      ? () => context.go(role == 'host' ? '/host' : '/user') // TODO: POST /auth/otp/send, verify screen
                      : null,
                  child: const Text('Continue', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ),
        ),
      );
}
