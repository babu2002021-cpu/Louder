import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config.dart';
import 'models.dart';
import 'services/api.dart';
import 'services/real_api.dart';

/// Real server when kBaseUrl is set in lib/config.dart, otherwise demo mode.
final apiProvider = Provider<Api>((_) => kBaseUrl.isEmpty ? MockApi() : RealApi());

final roleProvider = StateProvider<String>((_) => 'user');
final userTabProvider = StateProvider<int>((_) => 0);
final hostTabProvider = StateProvider<int>((_) => 0);
final onlineProvider = StateProvider<bool>((_) => false);
final languageProvider = StateProvider<String?>((_) => null);

final meProvider = FutureProvider.autoDispose<Me>((ref) => ref.read(apiProvider).me());
final historyProvider = FutureProvider.autoDispose<List<LogItem>>((ref) => ref.read(apiProvider).history());
final payoutsProvider = FutureProvider.autoDispose<List<PayoutItem>>((ref) => ref.read(apiProvider).payouts());
final hostsProvider = FutureProvider.autoDispose<List<Host>>((ref) {
  final lang = ref.watch(languageProvider);
  return ref.read(apiProvider).hosts(lang);
});

final kycStatusProvider = FutureProvider.autoDispose<String>((ref) => ref.read(apiProvider).kycStatus());
final dndProvider = StateProvider<bool>((_) => false);
