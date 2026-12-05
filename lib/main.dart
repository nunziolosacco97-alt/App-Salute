import 'package:flutter/material.dart';

import 'data/store.dart';
import 'platform/reminders.dart';
import 'platform/salute_health.dart';
import 'screens/home.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.load();
  // Sincronizzazione silenziosa con Health Connect (solo Android).
  saluteHealth.sync();
  await reminders.load();
  reminders.reschedule();
  store.addListener(reminders.reschedule);
  runApp(const AppSalute());
}

class AppSalute extends StatelessWidget {
  const AppSalute({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'App Salute',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: C.top,
      colorScheme: ColorScheme.fromSeed(seedColor: C.accent),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SlideFadeTransitions(),
          TargetPlatform.iOS: SlideFadeTransitions(),
          TargetPlatform.windows: SlideFadeTransitions(),
          TargetPlatform.linux: SlideFadeTransitions(),
          TargetPlatform.macOS: SlideFadeTransitions(),
        },
      ),
    ),
    home: const Root(),
  );
}

/// Pagina radice: mostra la sezione scelta nella dock, con una transizione
/// che scorre nella direzione del cambio.
class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  Section _prev = currentSection.value;
  int _dir = 1;

  Widget _page(Section s) => switch (s) {
    Section.sport => const SportPage(),
    Section.cibo => const CiboPage(),
    Section.movimento => const MovimentoPage(),
    Section.peso => const PesoPage(),
    Section.benessere => const BenesserePage(),
  };

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Section>(
    valueListenable: currentSection,
    builder: (_, s, __) {
      if (s != _prev) {
        _dir = s.index > _prev.index ? 1 : -1;
        _prev = s;
      }
      return Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) {
            final incoming = (child.key as ValueKey<Section>).value == s;
            final dx = incoming ? .12 * _dir : -.12 * _dir;
            return FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(
                  begin: Offset(dx, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(key: ValueKey(s), child: _page(s)),
        ),
      );
    },
  );
}
