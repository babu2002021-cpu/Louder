import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../services/api.dart';
import '../state.dart';
import '../theme.dart';

class UserShell extends ConsumerWidget {
  const UserShell({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = ref.watch(userTabProvider);
    return Scaffold(
      extendBody: true,
      body: LouderBg(
        child: SafeArea(bottom: false, child: IndexedStack(index: i, children: const [HostsTab(), PackagesTab(), RecentTab()])),
      ),
      bottomNavigationBar: GlassNav(
        index: i,
        onTap: (v) => ref.read(userTabProvider.notifier).state = v,
        items: const [
          NavItem(Icons.people_alt_rounded, 'Hosts'),
          NavItem(Icons.local_offer_rounded, 'Packages'),
          NavItem(Icons.history_rounded, 'Recent'),
        ],
      ),
    );
  }
}

class HostsTab extends ConsumerStatefulWidget {
  const HostsTab({super.key});
  @override
  ConsumerState<HostsTab> createState() => _HostsTabState();
}

class _HostsTabState extends ConsumerState<HostsTab> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted) ref.invalidate(hostsProvider);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _call(Host h, bool video) async {
    final api = ref.read(apiProvider);
    try {
      final args = await api.startCall(h, video);
      if (!mounted) return;
      await context.push('/call', extra: args);
      ref.invalidate(meProvider);
      ref.invalidate(historyProvider);
      ref.invalidate(hostsProvider);
    } on ApiError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      if (e.message.toLowerCase().contains('coins')) ref.read(userTabProvider.notifier).state = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final coins = ref.watch(meProvider).valueOrNull?.coins ?? 0;
    final hosts = ref.watch(hostsProvider);
    final lang = ref.watch(languageProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(hostsProvider);
        ref.invalidate(meProvider);
      },
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
        Row(children: [
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Welcome back', style: TextStyle(fontSize: 11, color: C.muted)),
              Text('Find someone to talk', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            ]),
          ),
          IconButton(
            onPressed: () async {
              await ref.read(apiProvider).logout();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded, size: 20, color: C.muted),
          ),
          CoinChip(text: '$coins', onTap: () => ref.read(userTabProvider.notifier).state = 1),
        ]),
        const SizedBox(height: 14),
        SizedBox(
          height: 40,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final l in const [null, 'Tamil', 'English', 'Hindi'])
              FilterPill(label: l ?? 'All', on: lang == l, onTap: () => ref.read(languageProvider.notifier).state = l),
          ]),
        ),
        const SizedBox(height: 10),
        ...hosts.when<List<Widget>>(
          loading: () => [const Padding(padding: EdgeInsets.only(top: 60), child: Center(child: CircularProgressIndicator()))],
          error: (e, _) => [Padding(padding: const EdgeInsets.only(top: 60), child: Center(child: Text('$e', textAlign: TextAlign.center, style: const TextStyle(color: C.muted))))],
          data: (list) => list.isEmpty
              ? [const Padding(padding: EdgeInsets.only(top: 60), child: Center(child: Text('No hosts online right now.\nPull down to refresh.', textAlign: TextAlign.center, style: TextStyle(color: C.muted))))]
              : [for (final h in list) HostCard(host: h, onCall: (v) => _call(h, v))],
        ),
      ]),
    );
  }
}

class HostCard extends StatelessWidget {
  final Host host;
  final void Function(bool video) onCall;
  const HostCard({super.key, required this.host, required this.onCall});
  @override
  Widget build(BuildContext context) => Glass(
        child: Row(children: [
          GradAvatar(g: gradFor(host.name)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(host.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(width: 6),
                const Icon(Icons.star_rounded, size: 15, color: C.gold),
                Text(host.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 12, color: C.muted)),
              ]),
              const SizedBox(height: 2),
              const Row(children: [
                Icon(Icons.circle, size: 8, color: C.mint),
                SizedBox(width: 5),
                Text('Online now', style: TextStyle(color: C.mint, fontSize: 11)),
              ]),
              const SizedBox(height: 2),
              Text('${host.languages.join(' · ')} · ${host.coinsPerMin} coins/min', style: const TextStyle(fontSize: 11, color: C.muted)),
            ]),
          ),
          RoundBtn(icon: Icons.call, bg: C.green, fg: C.ink, onTap: () => onCall(false)),
          const SizedBox(width: 8),
          RoundBtn(icon: Icons.videocam, bg: C.blue, fg: Colors.white, onTap: () => onCall(true)),
        ]),
      );
}

class PackagesTab extends ConsumerWidget {
  const PackagesTab({super.key});

  String _tag(CoinPack p) => p.id == 3 ? 'Most popular' : (p.id == 4 ? 'Best value' : '');

  Future<void> _buy(BuildContext context, WidgetRef ref, CoinPack p) async {
    try {
      await ref.read(apiProvider).topUp(p);
      ref.invalidate(meProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${p.coins + p.bonus} coins added')));
      }
    } on ApiError catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coins = ref.watch(meProvider).valueOrNull?.coins ?? 0;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
      const Text('Packages', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2563EB), Color(0xFF7C3AED)]),
          boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withOpacity(.35), blurRadius: 30, offset: const Offset(0, 14))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your balance', style: TextStyle(color: Colors.white70, fontSize: 12)),
          Text('$coins coins', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800)),
        ]),
      ),
      const SizedBox(height: 20),
      const Text('Buy coins', style: TextStyle(color: C.muted, fontSize: 12)),
      const SizedBox(height: 2),
      const Text('1 coin = ₹1. Pay with UPI, cards or netbanking.', style: TextStyle(color: C.muted, fontSize: 11)),
      const SizedBox(height: 12),
      for (final p in kPacks) _packCard(context, ref, p),
    ]);
  }

  Widget _packCard(BuildContext context, WidgetRef ref, CoinPack p) {
    final tag = _tag(p);
    final best = p.id == 4;
    return GestureDetector(
      onTap: () => _buy(context, ref, p),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(colors: best
              ? [C.green.withOpacity(.22), C.green.withOpacity(.05)]
              : [Colors.white.withOpacity(.10), Colors.white.withOpacity(.04)]),
          border: Border.all(color: best ? C.green.withOpacity(.6) : Colors.white.withOpacity(.10)),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('${p.coins} coins', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                if (tag.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: C.gold, borderRadius: BorderRadius.circular(99)),
                    child: Text(tag, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF3A2000))),
                  ),
                ],
              ]),
              const SizedBox(height: 3),
              Text(p.bonus > 0 ? '+${p.bonus} bonus coins' : 'No bonus', style: const TextStyle(fontSize: 12, color: C.muted)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(color: C.green, borderRadius: BorderRadius.circular(99)),
            child: Text('₹${p.pricePaise ~/ 100}', style: const TextStyle(fontWeight: FontWeight.w800, color: C.ink)),
          ),
        ]),
      ),
    );
  }
}

class RecentTab extends ConsumerWidget {
  const RecentTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = ref.watch(historyProvider);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
      const Text('Recent calls', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      const SizedBox(height: 14),
      ...h.when<List<Widget>>(
        loading: () => [const Center(child: CircularProgressIndicator())],
        error: (e, _) => [Text('$e', style: const TextStyle(color: C.muted))],
        data: (list) => list.isEmpty
            ? [const Padding(padding: EdgeInsets.only(top: 50), child: Center(child: Text('No calls yet.\nPick an online host to start.', textAlign: TextAlign.center, style: TextStyle(color: C.muted))))]
            : [
                for (final x in list)
                  Glass(
                    child: Row(children: [
                      GradAvatar(g: gradFor(x.title), size: 40, ring: false),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(x.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(x.detail, style: const TextStyle(fontSize: 11, color: C.muted)),
                        ]),
                      ),
                      Text(x.amount, style: const TextStyle(fontWeight: FontWeight.w700, color: C.mint)),
                    ]),
                  ),
              ],
      ),
    ]);
  }
}
