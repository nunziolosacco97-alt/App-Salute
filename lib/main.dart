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
    ),
    home: const Root(),
  );
}

/// Pagina radice: mostra la sezione scelta nella dock.
class Root extends StatelessWidget {
  const Root({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Section>(
    valueListenable: currentSection,
    builder: (_, s, __) => Scaffold(
      body: switch (s) {
        Section.sport => const SportPage(),
        Section.cibo => const CiboPage(),
        Section.movimento => const MovimentoPage(),
        Section.peso => const PesoPage(),
        Section.benessere => const BenesserePage(),
      },
    ),
  );
}
