import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const navy = Color(0xFF060B2C);
  static const blue = Color(0xFF1D4ED8);
  static const green = Color(0xFF16C979);
  static const mint = Color(0xFF5CFFB0);
  static const gold = Color(0xFFF59E0B);
  static const muted = Color(0xFF9FB0F0);
  static const ink = Color(0xFF04301B);
  static const red = Color(0xFFE5484D);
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

const _pal = [
  [Color(0xFFF59E0B), Color(0xFFEF4444)],
  [Color(0xFFEC4899), Color(0xFF8B5CF6)],
  [Color(0xFF06B6D4), Color(0xFF3B82F6)],
  [Color(0xFF14B8A6), Color(0xFF84CC16)],
];
List<Color> gradFor(String s) => _pal[(s.isEmpty ? 0 : s.codeUnitAt(0)) % _pal.length];

class LouderBg extends StatelessWidget {
  final Widget child;
  const LouderBg({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.scaffoldBackgroundColor,
        gradient: RadialGradient(
          center: const Alignment(.9, -1.1),
          radius: 1.1,
          colors: [t.colorScheme.primary.withOpacity(.45), t.scaffoldBackgroundColor.withOpacity(0)],
        ),
      ),
      child: child,
    );
  }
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
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(colors: [Colors.white.withOpacity(.10), Colors.white.withOpacity(.04)]),
          border: Border.all(color: Colors.white.withOpacity(.10)),
        ),
        child: child,
      );
}

class GradAvatar extends StatelessWidget {
  final List<Color> g;
  final double size;
  final bool ring;
  const GradAvatar({super.key, required this.g, this.size = 54, this.ring = true});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: g),
          boxShadow: ring ? const [BoxShadow(color: C.navy, spreadRadius: 2), BoxShadow(color: C.mint, spreadRadius: 4)] : null,
        ),
        child: Icon(Icons.person_rounded, size: size * .62, color: Colors.white.withOpacity(.92)),
      );
}

class RoundBtn extends StatelessWidget {
  final IconData icon;
  final Color bg, fg;
  final double size;
  final VoidCallback onTap;
  const RoundBtn({super.key, required this.icon, required this.bg, required this.fg, required this.onTap, this.size = 42});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            boxShadow: [BoxShadow(color: bg.withOpacity(.4), blurRadius: 14, offset: const Offset(0, 6))],
          ),
          child: Icon(icon, color: fg, size: size * .45),
        ),
      );
}

class FilterPill extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const FilterPill({super.key, required this.label, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: on ? C.green : Colors.white.withOpacity(.06),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: on ? C.green : Colors.white.withOpacity(.14)),
          ),
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: on ? FontWeight.w700 : FontWeight.w500, color: on ? C.ink : const Color(0xFFC6D2FF))),
        ),
      );
}

class CoinChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const CoinChip({super.key, required this.text, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), gradient: const LinearGradient(colors: [Color(0xFFFBBF24), C.gold])),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFFFF3C4), border: Border.all(color: const Color(0xFFD98A00), width: 3)),
            ),
            const SizedBox(width: 6),
            Text(text, style: const TextStyle(color: Color(0xFF4A2A00), fontWeight: FontWeight.w700, fontSize: 12)),
          ]),
        ),
      );
}

class NavItem {
  final IconData icon;
  final String label;
  const NavItem(this.icon, this.label);
}

class GlassNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<NavItem> items;
  const GlassNav({super.key, required this.index, required this.onTap, required this.items});
  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF111A44),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(.10)),
          ),
          child: Row(children: [
            for (var k = 0; k < items.length; k++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(k),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: k == index ? C.mint.withOpacity(.14) : Colors.transparent, borderRadius: BorderRadius.circular(18)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(items[k].icon, size: 22, color: k == index ? C.mint : C.muted),
                      const SizedBox(height: 2),
                      Text(items[k].label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: k == index ? C.mint : C.muted)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      );
}

class PulseAvatar extends StatefulWidget {
  final String name;
  const PulseAvatar({super.key, required this.name});
  @override
  State<PulseAvatar> createState() => _PulseAvatarState();
}

class _PulseAvatarState extends State<PulseAvatar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 210,
        height: 210,
        child: Stack(alignment: Alignment.center, children: [
          for (final d in const [0.0, 0.5])
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final t = (_c.value + d) % 1.0;
                return Opacity(
                  opacity: 1 - t,
                  child: Container(
                    width: 120 + 90 * t,
                    height: 120 + 90 * t,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.mint.withOpacity(.6), width: 2)),
                  ),
                );
              },
            ),
          GradAvatar(g: gradFor(widget.name), size: 120),
        ]),
      );
}

/// Users get the blue-navy theme. Hosts get a separate deep-green theme with green accents.
ThemeData louderThemeFor(String role) {
  final host = role == 'host';
  final accent = host ? C.green : C.blue;
  final bg = host ? const Color(0xFF031A16) : C.navy;
  final base = louderTheme();
  return base.copyWith(
    scaffoldBackgroundColor: bg,
    colorScheme: base.colorScheme.copyWith(primary: accent, secondary: host ? C.mint : C.green, surface: bg),
  );
}
