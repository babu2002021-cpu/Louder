import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'services/push.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Push.init();
  runApp(const ProviderScope(child: LouderApp()));
}

class LouderApp extends StatelessWidget {
  const LouderApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Louder',
        debugShowCheckedModeBanner: false,
        theme: louderTheme(),
        routerConfig: router,
      );
}
