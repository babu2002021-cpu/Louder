import 'package:go_router/go_router.dart';
import 'models.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/user_home.dart';
import 'screens/wallet_screen.dart';
import 'screens/host_home.dart';
import 'screens/call_screen.dart';

final router = GoRouter(routes: [
  GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
  GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
  GoRoute(path: '/user', builder: (_, __) => const UserHome()),
  GoRoute(path: '/wallet', builder: (_, __) => const WalletScreen()),
  GoRoute(path: '/host', builder: (_, __) => const HostHome()),
  GoRoute(
    path: '/call',
    builder: (_, s) {
      final a = s.extra as Map<String, dynamic>;
      return CallScreen(host: a['host'] as Host, video: a['video'] as bool, asHost: a['asHost'] as bool? ?? false);
    },
  ),
]);
