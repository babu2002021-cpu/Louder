import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../services/call_service.dart';
import '../state.dart';
import '../theme.dart';

class CallScreen extends ConsumerStatefulWidget {
  final Host host;
  final bool video, asHost;
  const CallScreen({super.key, required this.host, required this.video, this.asHost = false});
  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  final _svc = CallService();
  Timer? _t;
  int sec = 0;
  bool muted = false;

  @override
  void initState() {
    super.initState();
    // Production: await _svc.join(url: livekitUrl, token: tokenFromServer, video: widget.video);
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => sec++));
  }

  int get minutes => (sec / 60).ceil().clamp(1, 9999);
  String get clock => '${(sec ~/ 60).toString().padLeft(2, '0')}:${(sec % 60).toString().padLeft(2, '0')}';

  Future<void> _end() async {
    _t?.cancel();
    await _svc.leave();
    final amount = minutes * widget.host.coinsPerMin;
    // Demo-only. In production the server bills each minute and pushes balance.updated.
    if (widget.asHost) {
      ref.read(earningsProvider.notifier).state += amount ~/ 2;
    } else {
      final c = ref.read(coinsProvider);
      ref.read(coinsProvider.notifier).state = (c - amount).clamp(0, 1 << 30);
    }
    if (mounted) context.pop();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cost = minutes * widget.host.coinsPerMin;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.5), radius: 1, colors: [C.blue, C.navy])),
        child: SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            CircleAvatar(radius: 64, backgroundColor: C.blue, child: Text(widget.host.name[0], style: const TextStyle(fontSize: 48))),
            const SizedBox(height: 16),
            Text(widget.host.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            Text(clock, style: const TextStyle(color: C.muted, fontSize: 15)),
            const SizedBox(height: 14),
            Chip(label: Text(widget.asHost ? '₹${cost ~/ 2} earned' : '$cost coins used', style: const TextStyle(color: Color(0xFFFDE68A)))),
            const SizedBox(height: 40),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton.filledTonal(
                iconSize: 28, onPressed: () { setState(() => muted = !muted); _svc.setMuted(muted); },
                icon: Icon(muted ? Icons.mic_off : Icons.mic),
              ),
              const SizedBox(width: 24),
              IconButton.filled(
                iconSize: 34, style: IconButton.styleFrom(backgroundColor: const Color(0xFFE5484D), padding: const EdgeInsets.all(18)),
                onPressed: _end, icon: const Icon(Icons.call_end),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
