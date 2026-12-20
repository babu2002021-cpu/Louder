import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) context.go('/login'); // later: check stored token, go to /user or /host
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [C.blue, Color(0xFF0B1F6B), C.navy]),
          ),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 96, height: 96, padding: const EdgeInsets.only(bottom: 22),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (final h in [16.0, 26.0, 36.0, 48.0]) ...[
                    Container(width: 11, height: h,
                        decoration: BoxDecoration(color: h == 48 ? C.green : C.blue, borderRadius: BorderRadius.circular(6))),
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
