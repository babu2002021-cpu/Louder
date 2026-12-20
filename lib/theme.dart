import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const navy = Color(0xFF060B2C);
  static const blue = Color(0xFF1D4ED8);
  static const green = Color(0xFF16C979);
  static const mint = Color(0xFF5CFFB0);
  static const gold = Color(0xFFF59E0B);
  static const muted = Color(0xFF9FB0F0);
}

ThemeData louderTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: C.navy,
    colorScheme: const ColorScheme.dark(primary: C.green, secondary: C.blue, surface: C.navy),
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
  );
}

class Glass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Glass({super.key, required this.child, this.padding = const EdgeInsets.all(12)});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.07),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(.1)),
        ),
        child: child,
      );
}
