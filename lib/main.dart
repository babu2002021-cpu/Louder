import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'services/push.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Push.init();
  runApp(const ProviderScope(child: LouderApp()));
}

class LouderApp extends ConsumerWidget {
  const LouderApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(roleProvider);
    return MaterialApp.router(
      title: 'Louder',
      debugShowCheckedModeBanner: false,
      theme: louderThemeFor(role),
      routerConfig: router,
    );
  }
}
