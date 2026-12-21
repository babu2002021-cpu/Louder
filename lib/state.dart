import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';
import 'services/api.dart';

final apiProvider = Provider<Api>((_) => MockApi());

final roleProvider = StateProvider<String>((_) => 'user');
final userTabProvider = StateProvider<int>((_) => 0);
final hostTabProvider = StateProvider<int>((_) => 0);
final onlineProvider = StateProvider<bool>((_) => false);
final languageProvider = StateProvider<String?>((_) => null);

final meProvider = FutureProvider.autoDispose<Me>((ref) => ref.read(apiProvider).me());
final historyProvider = FutureProvider.autoDispose<List<LogItem>>((ref) => ref.read(apiProvider).history());
final payoutsProvider = FutureProvider.autoDispose<List<int>>((ref) => ref.read(apiProvider).payouts());
final hostsProvider = FutureProvider.autoDispose<List<Host>>((ref) {
  final lang = ref.watch(languageProvider);
  return ref.read(apiProvider).hosts(lang);
});
