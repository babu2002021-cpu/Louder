import 'package:go_router/go_router.dart';
import 'models.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/user_home.dart';
import 'screens/host_home.dart';
import 'screens/call_screen.dart';

final router = GoRouter(routes: [
  GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
  GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
  GoRoute(path: '/user', builder: (_, __) => const UserShell()),
  GoRoute(path: '/host', builder: (_, __) => const HostShell()),
  GoRoute(path: '/call', builder: (_, s) => CallScreen(args: s.extra as CallArgs)),
]);
