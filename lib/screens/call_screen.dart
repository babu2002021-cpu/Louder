import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../services/api.dart';
import '../state.dart';
import '../theme.dart';

class CallScreen extends ConsumerStatefulWidget {
  final CallArgs args;
  const CallScreen({super.key, required this.args});
  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  Timer? _t;
  int sec = 0;
  bool muted = false, speaker = false;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => sec++));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  String get clock => '${(sec ~/ 60).toString().padLeft(2, '0')}:${(sec % 60).toString().padLeft(2, '0')}';

  void _end() {
    _t?.cancel();
    final api = ref.read(apiProvider);
    if (api is MockApi) api.finishMock(widget.args, sec);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.args;
    final minutes = sec == 0 ? 1 : (sec / 60).ceil();
    final meter = a.asHost ? '₹${minutes * a.rate * 50 ~/ 100} earned' : '${minutes * a.rate} coins used';
    Widget ctl(IconData i, bool on, VoidCallback f) =>
        RoundBtn(icon: i, bg: on ? Colors.white : Colors.white.withOpacity(.14), fg: on ? C.navy : Colors.white, size: 60, onTap: f);
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), radius: 1, colors: [C.blue, C.navy])),
          child: SafeArea(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              PulseAvatar(name: a.name),
              const SizedBox(height: 14),
              Text(a.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              Text(clock, style: const TextStyle(color: Color(0xFFBFD0FF), fontSize: 15)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(99)),
                child: Text(meter, style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.w600, fontSize: 12)),
              ),
              const SizedBox(height: 46),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ctl(muted ? Icons.mic_off_rounded : Icons.mic_rounded, muted, () => setState(() => muted = !muted)),
                const SizedBox(width: 22),
                RoundBtn(icon: Icons.call_end_rounded, bg: C.red, fg: Colors.white, size: 72, onTap: _end),
                const SizedBox(width: 22),
                ctl(Icons.volume_up_rounded, speaker, () => setState(() => speaker = !speaker)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
