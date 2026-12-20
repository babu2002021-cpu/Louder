class Host {
  final String id, name;
  final int coinsPerMin;
  final double rating;
  final List<String> languages;
  const Host(this.id, this.name, this.coinsPerMin, this.rating, this.languages);

  factory Host.fromJson(Map<String, dynamic> j) => Host(
        j['id'], j['display_name'], j['coins_per_min'],
        (j['rating'] as num).toDouble(), List<String>.from(j['languages']));
}

class CoinPack {
  final int coins, bonus, pricePaise;
  const CoinPack(this.coins, this.bonus, this.pricePaise);
}
