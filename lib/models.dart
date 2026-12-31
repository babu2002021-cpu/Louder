class Host {
  final String id, name;
  final int coinsPerMin;
  final double rating;
  final List<String> languages;
  const Host(this.id, this.name, this.coinsPerMin, this.rating, this.languages);

  factory Host.fromJson(Map<String, dynamic> j) => Host(
        j['id'].toString(),
        j['display_name'].toString(),
        (j['coins_per_min'] as num).toInt(),
        (j['rating'] as num).toDouble(),
        List<String>.from(j['languages'] ?? const []),
      );
}

class CoinPack {
  final int id, coins, bonus, pricePaise;
  const CoinPack(this.id, this.coins, this.bonus, this.pricePaise);
}

class Me {
  final String name;
  final int coins, earningsPaise, todayPaise;
  final bool online;
  const Me(this.name, this.coins, this.earningsPaise, this.todayPaise, {this.online = false});
}

class LogItem {
  final String title, detail, amount;
  const LogItem(this.title, this.detail, this.amount);
}

class CallArgs {
  final String callId, name;
  final bool video, asHost;
  final int rate;
  const CallArgs({required this.callId, required this.name, required this.video, required this.asHost, required this.rate});
}

class IncomingCall {
  final String callId, caller;
  final bool video;
  const IncomingCall(this.callId, this.caller, this.video);
}

class PayoutItem {
  final int rupees;
  final String status; // requested | paid | rejected
  const PayoutItem(this.rupees, this.status);
}
