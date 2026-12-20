import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state.dart';
import '../theme.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coins = ref.watch(coinsProvider);
    final packs = ref.read(apiProvider).packs();
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF7C3AED)]),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Your balance', style: TextStyle(color: Colors.white70)),
            Text('$coins coins', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800)),
          ]),
        ),
        const SizedBox(height: 18),
        const Text('Recharge with UPI', style: TextStyle(color: C.muted)),
        const SizedBox(height: 10),
        for (final p in packs)
          Glass(
            child: ListTile(
              title: Text('${p.coins} coins', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(p.bonus > 0 ? '+${p.bonus} bonus' : 'No bonus'),
              trailing: FilledButton(
                onPressed: () {
                  // Production: POST /payments/order -> open Razorpay checkout -> server webhook credits coins.
                  // The app NEVER adds coins itself. This line is demo-only:
                  ref.read(coinsProvider.notifier).state += p.coins + p.bonus;
                },
                child: Text('₹${p.pricePaise ~/ 100}'),
              ),
            ),
          ),
      ]),
    );
  }
}
