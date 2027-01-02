import 'dart:math';
import '../models.dart';

const kPacks = [
  CoinPack(1, 149, 0, 14900),
  CoinPack(2, 249, 20, 24900),
  CoinPack(3, 399, 32, 39900),
  CoinPack(4, 699, 56, 69900),
];

class ApiError implements Exception {
  final String message;
  ApiError(this.message);
  @override
  String toString() => message;
}

abstract class Api {
  Future<Me> me();
  Future<List<Host>> hosts(String? lang);
  Future<void> topUp(CoinPack p);
  Future<List<LogItem>> history();
  Future<void> setOnline(bool on);
  Future<String> kycStatus();
  Future<List<PayoutItem>> payouts();
  Future<void> withdraw({String? upiId});
  Future<String> savedUpi();
  Future<CallArgs> startCall(Host h, bool video);
  Future<IncomingCall?> incoming();
  Future<CallArgs> acceptCall(IncomingCall c);
  Future<void> declineCall(IncomingCall c);
  Future<void> logout();
}

/// Demo mode: fake data kept in memory. Used while kBaseUrl is empty.
class MockApi implements Api {
  int coins = 120, earn = 0, today = 0;
  final List<LogItem> log = [];
  final List<PayoutItem> paid = [];
  static const _hosts = [
    Host('1', 'Priya', 6, 4.9, ['Tamil', 'English']),
    Host('2', 'Kavya', 8, 4.8, ['Tamil', 'Hindi']),
    Host('3', 'Meena', 5, 4.7, ['Tamil']),
    Host('4', 'Divya', 10, 5.0, ['Tamil', 'English']),
  ];

  @override
  Future<Me> me() async => Me('Demo', coins, earn, today);

  @override
  Future<List<Host>> hosts(String? lang) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return lang == null ? _hosts : _hosts.where((h) => h.languages.contains(lang)).toList();
  }

  @override
  Future<void> topUp(CoinPack p) async {
    coins += p.coins + p.bonus;
  }

  @override
  Future<List<LogItem>> history() async => List.of(log);

  @override
  Future<String> kycStatus() async => 'approved';

  @override
  Future<void> setOnline(bool on) async {}

  @override
  Future<List<PayoutItem>> payouts() async => List.of(paid);

  @override
  Future<String> savedUpi() async => '';

  @override
  Future<void> withdraw({String? upiId}) async {
    if (earn < 4000) throw ApiError('Minimum withdrawal is ₹40');
    paid.insert(0, PayoutItem(earn ~/ 100, 'requested'));
    earn = 0;
  }

  @override
  Future<CallArgs> startCall(Host h, bool video) async {
    if (coins < h.coinsPerMin * 2) throw ApiError('Not enough coins. Recharge to call.');
    return CallArgs(callId: 'mock', name: h.name, video: video, asHost: false, rate: h.coinsPerMin);
  }

  @override
  Future<IncomingCall?> incoming() async => null;

  @override
  Future<CallArgs> acceptCall(IncomingCall c) async =>
      CallArgs(callId: 'mock', name: c.caller, video: c.video, asHost: true, rate: 6);

  @override
  Future<void> declineCall(IncomingCall c) async {}

  @override
  Future<void> logout() async {}

  void finishMock(CallArgs a, int seconds) {
    final minutes = max(1, (seconds / 60).ceil());
    if (a.asHost) {
      final e = minutes * a.rate * 50;
      earn += e;
      today += e;
      log.insert(0, LogItem(a.name, '$minutes min', '+₹${e ~/ 100}'));
    } else {
      final cost = minutes * a.rate;
      coins = max(0, coins - cost);
      log.insert(0, LogItem(a.name, '$minutes min', '−$cost coins'));
    }
  }
}
