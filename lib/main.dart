import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();  // enable after adding Firebase config files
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
