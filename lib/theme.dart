import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Palette "Lavanda chiara" (vedi docs/spiegazione-app.md).
class C {
  static const ink = Color(0xFF1C1D2B);
  static const mute = Color(0xFF5A5E7A);
  static const line = Color(0xFFDCDEF0);
  static const accent = Color(0xFF5A6DF0);
  static const accent2 = Color(0xFF8B97F3);
  static const accent3 = Color(0xFFB9C1FA);
  static const pink = Color(0xFFF3D3EA);
  static const dark = Color(0xFF2A2B3D);
  static const chip = Color(0xFFEEF0FB);
  static const track = Color(0xFFD6D9EE);
  static const top = Color(0xFFF7F7FE);
  static const bottom = Color(0xFFD2C6F5);
  static const bad = Color(0xFFC9372C);
  static const badBg = Color(0xFFFDECEB);
  static Color glass = Colors.white.withValues(alpha: .6);
}

TextStyle outfit(
  double size, {
  FontWeight w = FontWeight.w400,
  Color color = C.ink,
  double ls = 0,
  double? h,
}) => TextStyle(
  fontFamily: 'Outfit',
  fontSize: size,
  fontWeight: w,
  color: color,
  letterSpacing: ls,
  height: h,
);

/// Numeri grandi in Ndot 57 (Nothing). Il file sta in assets/fonts/ndot/ ed è
/// escluso da git: va copiato a mano su ogni PC (vedi README).
TextStyle ndot(double size, {Color color = C.ink, double ls = 0}) => TextStyle(
  fontFamily: 'Ndot57',
  fontSize: size,
  color: color,
  letterSpacing: ls,
);

/// Etichetta in maiuscolo spaziata.
Widget label(
  String t, {
  Color color = C.mute,
  double size = 11,
  double ls = 1.5,
}) => Text(
  t,
  style: outfit(size, color: color, ls: ls),
);

/// Sfera lavanda: metà alta nitida, metà bassa sfumata.
class Orb extends StatelessWidget {
  final double size;
  final Widget? child;
  const Orb({super.key, required this.size, this.child});
  @override
  Widget build(BuildContext context) {
    final grad = const RadialGradient(
      colors: [C.accent2, C.pink],
      stops: [0, .95],
    );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: .5,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(0, 1),
                      radius: 1,
                      colors: const [C.accent2, C.pink],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: ClipRect(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  heightFactor: .5,
                  child: Opacity(
                    opacity: .8,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: grad,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

/// Anello di puntini (calorie, macro).
class DotRing extends StatelessWidget {
  final double size, fraction, dot;
  final int count;
  final Color color;
  final Widget? child;
  const DotRing({
    super.key,
    required this.size,
    required this.fraction,
    this.dot = 2,
    this.count = 48,
    this.color = C.accent,
    this.child,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _RingPainter(fraction, dot, count, color),
      child: Center(child: child),
    ),
  );
}

class _RingPainter extends CustomPainter {
  final double f, dot;
  final int n;
  final Color color;
  _RingPainter(this.f, this.dot, this.n, this.color);
  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2 - dot - s.width * .05;
    final p = Paint();
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + 2 * math.pi * i / n;
      p.color = i < (f.clamp(0, 1) * n).round() ? color : C.track;
      c.drawCircle(
        Offset(s.width / 2 + r * math.cos(a), s.height / 2 + r * math.sin(a)),
        dot,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.f != f || o.color != color;
}

enum Section { sport, cibo, movimento, peso, benessere }

/// Sezione attiva della dock; i tap la cambiano e tornano alla pagina radice.
final ValueNotifier<Section> currentSection = ValueNotifier(Section.sport);

/// Pagina telefono: sfondo lavanda, intestazione, contenuto e dock.
class PhonePage extends StatelessWidget {
  final String title, right;
  final Widget body;
  final Section? dock;
  final String? dockLabel;
  final Widget? action;
  final VoidCallback? onDockActive;
  const PhonePage({
    super.key,
    required this.title,
    required this.right,
    required this.body,
    this.dock,
    this.dockLabel,
    this.action,
    this.onDockActive,
  });
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [.35, 1],
        colors: [C.top, C.bottom],
      ),
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: outfit(13, ls: 2.6),
                  ),
                ),
                const SizedBox(width: 8),
                Text(right, style: outfit(13, color: C.mute, ls: 1)),
              ],
            ),
            Expanded(child: Entrance(child: body)),
            if (action != null) ...[action!, const SizedBox(height: 14)],
            if (dock != null)
              Dock(
                active: dock!,
                activeLabel: dockLabel,
                onActiveTap: onDockActive,
              ),
          ],
        ),
      ),
    ),
  );
}

class Dock extends StatelessWidget {
  final Section active;
  final String? activeLabel;
  final VoidCallback? onActiveTap;
  const Dock({
    super.key,
    required this.active,
    this.activeLabel,
    this.onActiveTap,
  });
  static const _icons = {
    Section.sport: Icons.directions_run,
    Section.cibo: Icons.restaurant,
    Section.movimento: Icons.directions_walk,
    Section.peso: Icons.monitor_weight_outlined,
    Section.benessere: Icons.sentiment_satisfied_alt_outlined,
  };
  static const _names = {
    Section.sport: 'Sport',
    Section.cibo: 'Cibo',
    Section.movimento: 'Movimento',
    Section.peso: 'Peso',
    Section.benessere: 'Benessere',
  };
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final s in Section.values)
          s == active
              ? GestureDetector(
                  onTap: onActiveTap,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: C.dark,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(_icons[s], size: 18, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          activeLabel ?? _names[s]!,
                          style: outfit(13, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                )
              : _Press(
                  onTap: () {
                    currentSection.value = s;
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: C.chip,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_icons[s], size: 18, color: C.ink),
                  ),
                ),
      ],
    );
  }
}

/// Riga di statistiche tra due filetti.
class StatRow extends StatelessWidget {
  final List<(String, String)> items; // (etichetta, valore)
  final bool dotValue;
  final double valueSize;
  const StatRow(
    this.items, {
    super.key,
    this.dotValue = false,
    this.valueSize = 18,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .35),
      border: const Border.symmetric(horizontal: BorderSide(color: C.line)),
    ),
    child: IntrinsicHeight(
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  Text(items[i].$1, style: outfit(11, color: C.mute)),
                  const SizedBox(height: 3),
                  Text(
                    items[i].$2,
                    style: dotValue ? ndot(valueSize) : outfit(valueSize),
                  ),
                ],
              ),
            ),
            if (i < items.length - 1)
              const VerticalDivider(width: 1, color: C.line),
          ],
        ],
      ),
    ),
  );
}

class Glass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? ring;
  const Glass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.radius = 20,
    this.ring,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: ring != null ? .85 : .6),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: ring ?? C.line, width: ring != null ? 1.5 : 1),
    ),
    child: child,
  );
}

class Bar extends StatelessWidget {
  final double fraction;
  final double height;
  final Color color;
  const Bar(this.fraction, {super.key, this.height = 6, this.color = C.accent});
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: Stack(
      children: [
        Container(height: height, color: C.line),
        FractionallySizedBox(
          widthFactor: fraction.clamp(0, 1),
          child: Container(height: height, color: color),
        ),
      ],
    ),
  );
}

class Tag extends StatelessWidget {
  final String text;
  final bool dark;
  final Color? bg;
  const Tag(this.text, {super.key, this.dark = false, this.bg});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: dark ? C.dark : (bg ?? C.chip),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(text, style: outfit(12, color: dark ? Colors.white : C.ink)),
  );
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback? onTap;
  const PrimaryButton(this.text, this.icon, {super.key, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 54,
      padding: const EdgeInsets.fromLTRB(30, 0, 22, 0),
      decoration: BoxDecoration(
        color: C.dark,
        borderRadius: BorderRadius.circular(27),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: outfit(15, color: Colors.white)),
          const SizedBox(width: 14),
          Icon(icon, size: 18, color: Colors.white),
        ],
      ),
    ),
  );
}

/// Pallino blu accanto ai numeri grandi (vedi Sport e Peso).
Widget accentDot({double size = 8, double top = 6}) => Padding(
  padding: EdgeInsets.only(left: 6, top: top),
  child: Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: C.accent, shape: BoxShape.circle),
  ),
);

/// Il contenuto entra con una dissolvenza e una piccola salita.
class Entrance extends StatelessWidget {
  final Widget child;
  const Entrance({super.key, required this.child});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 450),
    curve: Curves.easeOutCubic,
    builder: (_, v, child) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 22 * (1 - v)), child: child),
    ),
    child: child,
  );
}

/// Tocco con rimpicciolimento, per i pulsanti tondi.
class _Press extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;
  const _Press({required this.onTap, required this.child});
  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => down = true),
    onTapCancel: () => setState(() => down = false),
    onTapUp: (_) => setState(() => down = false),
    onTap: widget.onTap,
    child: AnimatedScale(
      scale: down ? .85 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

/// Transizione tra pagine: entra da destra con dissolvenza.
class SlideFadeTransitions extends PageTransitionsBuilder {
  const SlideFadeTransitions();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(.07, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
