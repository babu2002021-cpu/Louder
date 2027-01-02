import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/real_api.dart';
import '../state.dart';
import '../theme.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    await Future.delayed(const Duration(milliseconds: 1600));
    final api = ref.read(apiProvider);
    if (api is RealApi) {
      await api.load();
      ref.read(roleProvider.notifier).state = api.role;
      if (api.token != null) {
        try {
          await api.me();
          if (mounted) context.go(api.role == 'host' ? '/host' : '/user');
          return;
        } catch (_) {}
      }
    }
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [C.blue, Color(0xFF0B1F6B), C.navy]),
          ),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.only(bottom: 22),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (final h in const [16.0, 26.0, 36.0, 48.0]) ...[
                    Container(width: 11, height: h, decoration: BoxDecoration(color: h == 48 ? C.green : C.blue, borderRadius: BorderRadius.circular(6))),
                    const SizedBox(width: 7),
                  ]
                ]),
              ),
              const SizedBox(height: 18),
              const Text('Louder', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('TALK · CONNECT · EARN', style: TextStyle(letterSpacing: 3, color: C.mint, fontSize: 12)),
            ]),
          ),
        ),
      );
}
