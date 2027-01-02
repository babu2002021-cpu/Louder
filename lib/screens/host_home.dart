import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../services/api.dart';
import '../services/push.dart';
import '../services/real_api.dart';
import '../state.dart';
import '../theme.dart';

String rupees(int paise) => '₹${(paise / 100).toStringAsFixed(paise % 100 == 0 ? 0 : 2)}';

class HostShell extends ConsumerWidget {
  const HostShell({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = ref.watch(hostTabProvider);
    return Scaffold(
      extendBody: true,
      body: LouderBg(
        child: SafeArea(bottom: false, child: IndexedStack(index: i, children: const [HostHomeTab(), EarningsTab(), ProfileTab()])),
      ),
      bottomNavigationBar: GlassNav(
        index: i,
        onTap: (v) => ref.read(hostTabProvider.notifier).state = v,
        items: const [
          NavItem(Icons.home_rounded, 'Home'),
          NavItem(Icons.bar_chart_rounded, 'Earnings'),
          NavItem(Icons.person_rounded, 'Profile'),
        ],
      ),
    );
  }
}

class IncomingDialog extends StatefulWidget {
  final IncomingCall c;
  const IncomingDialog({super.key, required this.c});
  @override
  State<IncomingDialog> createState() => _IncomingDialogState();
}

class _IncomingDialogState extends State<IncomingDialog> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    HapticFeedback.vibrate();
    _t = Timer.periodic(const Duration(milliseconds: 1400), (_) => HapticFeedback.vibrate());
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Dialog(
      backgroundColor: const Color(0xFF0B1450),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          GradAvatar(g: gradFor(c.caller), size: 84),
          const SizedBox(height: 16),
          Text(c.caller, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('Incoming ${c.video ? 'video' : 'voice'} call', style: const TextStyle(color: C.muted)),
          const SizedBox(height: 22),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            RoundBtn(icon: Icons.call_end, bg: C.red, fg: Colors.white, size: 64, onTap: () => Navigator.pop(context, false)),
            const SizedBox(width: 36),
            RoundBtn(icon: Icons.call, bg: C.green, fg: C.ink, size: 64, onTap: () => Navigator.pop(context, true)),
          ]),
        ]),
      ),
    );
  }
}

class HostHomeTab extends ConsumerStatefulWidget {
  const HostHomeTab({super.key});
  @override
  ConsumerState<HostHomeTab> createState() => _HostHomeTabState();
}

class _HostHomeTabState extends ConsumerState<HostHomeTab> with WidgetsBindingObserver {
  Timer? _t;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _t?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from a notification or the lock screen: look for a ringing call right away.
    if (state == AppLifecycleState.resumed) _poll();
  }

  void _startPolling() {
    _t?.cancel();
    _t = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
  }

  /// After the app restarts: restore the online switch from the server and register this phone for push.
  Future<void> _restore() async {
    final api = ref.read(apiProvider);
    if (api is! RealApi) return;
    try {
      final me = await api.me();
      if (me.online && !ref.read(onlineProvider)) {
        ref.read(onlineProvider.notifier).state = true;
        _startPolling();
      }
    } catch (_) {}
    final t = await Push.token();
    if (t != null) {
      try { await api.registerPush(t); } catch (_) {}
    }
    Push.onTokenRefresh((nt) {
      api.registerPush(nt).catchError((_) {});
    });
    _poll();
  }

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _poll() async {
    if (_busy || !mounted) return;
    try {
      final c = await ref.read(apiProvider).incoming();
      if (c != null) await _ring(c);
    } catch (_) {}
  }

  Future<void> _ring(IncomingCall c) async {
    _busy = true;
    Push.ring(c.caller, c.video ? 'video' : 'voice');
    try {
      final ok = await showDialog<bool>(context: context, barrierDismissible: false, builder: (_) => IncomingDialog(c: c));
      await Push.stopRing();
      final api = ref.read(apiProvider);
      if (ok == true) {
        final args = await api.acceptCall(c);
        if (!mounted) return;
        await context.push('/call', extra: args);
      } else {
        await api.declineCall(c);
      }
    } on ApiError catch (e) {
      _snack(e.message);
    } finally {
      _busy = false;
      Push.stopRing();
      if (mounted) {
        ref.invalidate(meProvider);
        ref.invalidate(historyProvider);
      }
    }
  }

  Future<void> _toggle() async {
    final on = !ref.read(onlineProvider);
    final kycOk = ref.read(kycStatusProvider).valueOrNull == 'approved';
    if (on && !kycOk) {
      _snack('KYC முடிச்சதுக்கு பிறகு online ஆகலாம்.');
      return;
    }
    try {
      await ref.read(apiProvider).setOnline(on);
      ref.read(onlineProvider.notifier).state = on;
      if (on) {
        _startPolling();
      } else {
        _t?.cancel();
      }
    } on ApiError catch (e) {
      _snack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = ref.watch(onlineProvider);
    final me = ref.watch(meProvider).valueOrNull;
    final kyc = ref.watch(kycStatusProvider).valueOrNull ?? 'pending';
    final approved = kyc == 'approved';
    final api = ref.read(apiProvider);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
      Row(children: [
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Host dashboard', style: TextStyle(fontSize: 11, color: C.muted)),
            Text('Louder Host', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          ]),
        ),
        CoinChip(text: rupees(me?.earningsPaise ?? 0), onTap: () => ref.read(hostTabProvider.notifier).state = 1),
      ]),
      const SizedBox(height: 22),
      Column(children: [
        const Text('Today’s earnings', style: TextStyle(color: C.muted, fontSize: 12)),
        Text(rupees(me?.todayPaise ?? 0), style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: C.mint)),
      ]),
      const SizedBox(height: 22),
      Glass(
        padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(online ? 'You are online' : 'You are offline', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(
                !approved
                    ? 'KYC முடிச்சதுக்கு பிறகு online ஆகலாம்.'
                    : (online ? 'Users can call you now.' : 'Turn on to receive calls.'),
                style: TextStyle(fontSize: 11, color: approved ? C.muted : C.gold),
              ),
            ]),
          ),
          Switch(
            value: online,
            activeColor: C.mint,
            onChanged: approved ? (_) => _toggle() : null,
          ),
        ]),
      ),
      const SizedBox(height: 14),
      if (online && api is MockApi)
        Center(
          child: TextButton(
            onPressed: () => _ring(const IncomingCall('mock', 'Arun', true)),
            child: const Text('Simulate an incoming call'),
          ),
        ),
      if (!online)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: C.gold.withOpacity(.12), borderRadius: BorderRadius.circular(16), border: Border.all(color: C.gold.withOpacity(.35))),
          child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Peak hours, 8–11 PM', style: TextStyle(fontSize: 12, color: Color(0xFFFDE68A))),
            Text('Go online to earn more', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFFDE68A))),
          ]),
        ),
    ]);
  }
}

class EarningsTab extends ConsumerWidget {
  const EarningsTab({super.key});

  Future<void> _withdraw(BuildContext context, WidgetRef ref, int earn) async {
    final api = ref.read(apiProvider);
    var saved = '';
    try {
      saved = await api.savedUpi();
    } catch (_) {}
    if (!context.mounted) return;
    final ctrl = TextEditingController(text: saved);
    final upi = await showDialog<String>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: const Color(0xFF0B1450),
        title: const Text('Withdraw to UPI'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('₹${earn ~/ 100} will be sent to this UPI ID within 24 hours.', style: const TextStyle(fontSize: 12, color: C.muted)),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'UPI ID', hintText: 'name@okhdfcbank', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          const Text('Check the UPI ID carefully. It must be in your own name.', style: TextStyle(fontSize: 11, color: Color(0xFFFDE68A))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dctx, ctrl.text.trim()), child: const Text('Withdraw')),
        ],
      ),
    );
    if (upi == null || upi.isEmpty) return;
    try {
      await api.withdraw(upiId: upi);
      ref.invalidate(meProvider);
      ref.invalidate(payoutsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Withdrawal requested. You will get the money within 24 hours.')));
      }
    } on ApiError catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earn = ref.watch(meProvider).valueOrNull?.earningsPaise ?? 0;
    final paid = ref.watch(payoutsProvider).valueOrNull ?? const <PayoutItem>[];
    final log = ref.watch(historyProvider).valueOrNull ?? const <LogItem>[];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
      const Text('Earnings', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2563EB), Color(0xFF7C3AED)]),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Available to withdraw', style: TextStyle(color: Colors.white70, fontSize: 12)),
          Text(rupees(earn), style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800)),
        ]),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 52,
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.green, foregroundColor: C.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          onPressed: earn < 4000 ? null : () => _withdraw(context, ref, earn),
          child: Text(earn < 4000 ? 'Earn ₹40 minimum to withdraw' : 'Withdraw to UPI', style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ),
      const SizedBox(height: 18),
      const Text('Withdrawal history', style: TextStyle(color: C.muted, fontSize: 12)),
      const SizedBox(height: 8),
      if (paid.isEmpty) const Text('No withdrawals yet.', style: TextStyle(color: C.muted, fontSize: 13)),
      for (final p in paid)
        Glass(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('₹${p.rupees}', style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              p.status == 'paid' ? 'Paid ✓' : p.status == 'rejected' ? 'Returned to wallet' : 'Processing',
              style: TextStyle(color: p.status == 'paid' ? C.mint : p.status == 'rejected' ? C.red : C.gold, fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ]),
        ),
      const SizedBox(height: 14),
      const Text('Recent calls', style: TextStyle(color: C.muted, fontSize: 12)),
      const SizedBox(height: 8),
      if (log.isEmpty) const Text('No calls yet.', style: TextStyle(color: C.muted, fontSize: 13)),
      for (final x in log)
        Glass(
          child: Row(children: [
            GradAvatar(g: gradFor(x.title), size: 38, ring: false),
            const SizedBox(width: 12),
            Expanded(child: Text('${x.title} · ${x.detail}')),
            Text(x.amount, style: const TextStyle(color: C.mint, fontWeight: FontWeight.w700)),
          ]),
        ),
    ]);
  }
}

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  static const _guidelines =
      '1. 18+ only. Do not give a false age.\n'
      '2. No nudity, sexual requests, threats or pressure for money.\n'
      '3. Do not share phone numbers, social IDs or UPI IDs with users outside the app.\n'
      '4. Do not record or share calls or screenshots of people without consent.\n'
      '5. No spam, fake profiles or abuse.\n\n'
      'Breaking these rules can lead to a warning, suspension or a permanent ban. Use Report to tell us about a problem.';

  void _snack(BuildContext context, String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _dialog(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: const Color(0xFF0B1450),
        title: Text(title),
        content: SingleChildScrollView(child: Text(body, style: const TextStyle(fontSize: 13, height: 1.5))),
        actions: [TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('OK'))],
      ),
    );
  }

  Widget _tile(String title, String sub, IconData icon, VoidCallback onTap, {Color? color}) => GestureDetector(
        onTap: onTap,
        child: Glass(
          child: Row(children: [
            Icon(icon, color: color ?? C.mint, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
                Text(sub, style: const TextStyle(fontSize: 11, color: C.muted)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: C.muted),
          ]),
        ),
      );

  Widget _quick(String label, IconData icon, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withOpacity(.06),
              border: Border.all(color: Colors.white.withOpacity(.1)),
            ),
            child: Column(children: [
              Icon(icon, color: C.mint, size: 22),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(meProvider).valueOrNull?.name ?? 'Host';
    final kyc = ref.watch(kycStatusProvider).valueOrNull ?? 'pending';
    final dnd = ref.watch(dndProvider);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
      const Text('My Profile', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      const SizedBox(height: 14),
      Glass(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            GradAvatar(g: gradFor(name), size: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(
                  kyc == 'approved' ? '✓ Verified host' : 'Verification pending',
                  style: TextStyle(color: kyc == 'approved' ? C.mint : C.gold, fontSize: 11),
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            _quick('Earnings', Icons.account_balance_wallet_rounded, () => ref.read(hostTabProvider.notifier).state = 1),
            _quick('History', Icons.history_rounded, () => ref.read(hostTabProvider.notifier).state = 1),
            _quick('Blocked', Icons.block_rounded, () => _snack(context, 'You have not blocked anyone.')),
          ]),
        ]),
      ),
      const SizedBox(height: 14),
      const Text('Settings & Support', style: TextStyle(fontSize: 13, color: C.muted)),
      const SizedBox(height: 8),
      _tile('Help & Support', 'Contact us for any problem', Icons.help_outline_rounded,
          () => _dialog(context, 'Help & Support', 'Email: support@louder.example\n\nWe reply within 24 hours.')),
      Glass(
        child: Row(children: [
          const Icon(Icons.do_not_disturb_on_outlined, color: C.mint, size: 22),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Do Not Disturb', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('Stop ring alerts while you are busy', style: TextStyle(fontSize: 11, color: C.muted)),
            ]),
          ),
          Switch(
            value: dnd,
            activeColor: C.green,
            onChanged: (v) => ref.read(dndProvider.notifier).state = v,
          ),
        ]),
      ),
      _tile('Community Guidelines', 'How we expect people to behave', Icons.shield_outlined,
          () => _dialog(context, 'Community Guidelines', _guidelines)),
      _tile('Account Privacy', 'Your data and deleting your account', Icons.lock_outline_rounded,
          () => _dialog(context, 'Account Privacy',
              'Your phone number and ID photos are never shown to users.\n\nPersonal data is removed when you delete your account. Payment records are kept as the law requires.')),
      _tile('Delete account', 'Permanently remove your account', Icons.delete_outline_rounded,
          () => _snack(context, 'Delete account will be added in the next update.'), color: C.red),
      _tile('Log out', 'Sign out from this phone', Icons.logout_rounded, () async {
        await ref.read(apiProvider).logout();
        ref.read(onlineProvider.notifier).state = false;
        if (context.mounted) context.go('/login');
      }),
    ]);
  }
}
