import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';
import 'services/api.dart';

final apiProvider = Provider((_) => Api());
final coinsProvider = StateProvider<int>((_) => 120);   // server is the source of truth in production
final earningsProvider = StateProvider<int>((_) => 0);  // rupees
final onlineProvider = StateProvider<bool>((_) => false);
final languageProvider = StateProvider<String?>((_) => null);

final hostsProvider = FutureProvider<List<Host>>((ref) {
  final lang = ref.watch(languageProvider);
  return ref.read(apiProvider).hosts(language: lang);
});
