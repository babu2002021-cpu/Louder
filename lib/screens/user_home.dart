import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';

class UserHome extends ConsumerWidget {
  const UserHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coins = ref.watch(coinsProvider);
    final hosts = ref.watch(hostsProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Find someone to talk', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
              ActionChip(
                backgroundColor: C.gold, label: Text('$coins', style: const TextStyle(color: Color(0xFF4A2A00), fontWeight: FontWeight.w700)),
                onPressed: () => context.push('/wallet'),
              ),
            ]),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final l in [null, 'Tamil', 'English', 'Hindi'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(l ?? 'All'), selected: lang == l,
                      onSelected: (_) => ref.read(languageProvider.notifier).state = l,
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: hosts.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Could not load hosts. Pull to retry.\n$e')),
                data: (list) => ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) => _HostCard(host: list[i], coins: coins),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  final Host host;
  final int coins;
  const _HostCard({required this.host, required this.coins});

  void _call(BuildContext c, bool video) {
    if (coins < host.coinsPerMin * 2) { // server also checks: at least 2 minutes of coins
      ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Not enough coins. Recharge to call.')));
      c.push('/wallet');
      return;
    }
    c.push('/call', extra: {'host': host, 'video': video});
  }

  @override
  Widget build(BuildContext context) => Glass(
        child: Row(children: [
          CircleAvatar(radius: 27, backgroundColor: C.blue, child: Text(host.name[0], style: const TextStyle(fontSize: 20))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${host.name}  ★ ${host.rating}', style: const TextStyle(fontWeight: FontWeight.w600)),
              const Text('● Online now', style: TextStyle(color: C.mint, fontSize: 11)),
              Text('${host.languages.join(' · ')} · ${host.coinsPerMin} coins/min', style: const TextStyle(color: C.muted, fontSize: 11)),
            ]),
          ),
          IconButton.filled(onPressed: () => _call(context, false), icon: const Icon(Icons.call), style: IconButton.styleFrom(backgroundColor: C.green, foregroundColor: Colors.black)),
          IconButton.filled(onPressed: () => _call(context, true), icon: const Icon(Icons.videocam), style: IconButton.styleFrom(backgroundColor: C.blue)),
        ]),
      );
}
