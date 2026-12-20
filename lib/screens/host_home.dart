import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';

class HostHome extends ConsumerWidget {
  const HostHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider);
    final earn = ref.watch(earningsProvider);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            const Align(alignment: Alignment.centerLeft, child: Text('Hi Priya', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
            const SizedBox(height: 20),
            const Text('Today’s earnings', style: TextStyle(color: C.muted)),
            Text('₹$earn', style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: C.mint)),
            const Spacer(),
            GestureDetector(
              // Production: POST /host/online {online: !online}, then keep a heartbeat every 15s
              onTap: () => ref.read(onlineProvider.notifier).state = !online,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 200, height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle, color: C.blue,
                  boxShadow: [BoxShadow(color: (online ? C.mint : C.blue).withOpacity(.25), blurRadius: 40, spreadRadius: online ? 18 : 8)],
                ),
                child: Center(
                  child: CircleAvatar(
                    radius: 40, backgroundColor: online ? C.mint : Colors.white,
                    child: Icon(Icons.power_settings_new, size: 38, color: online ? Colors.black : C.blue),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(online ? 'You are online. Users can call you.' : 'You are offline. Tap to go online.', style: const TextStyle(color: C.muted)),
            if (online)
              TextButton(
                onPressed: () => context.push('/call', extra: {'host': const Host('9', 'Arun', 6, 5, []), 'video': true, 'asHost': true}),
                child: const Text('Simulate an incoming call'),
              ),
            const Spacer(),
          ]),
        ),
      ),
    );
  }
}
