import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/store.dart';

/// Un promemoria: attivo/spento, ora, e se oggi serve ancora.
class Reminder {
  final int id;
  final String title, body;
  bool on;
  int hour, minute;
  final bool Function() alreadyDone; // true = oggi non serve avvisare
  Reminder(
    this.id,
    this.title,
    this.body,
    this.hour,
    this.minute,
    this.alreadyDone, {
    this.on = true,
  });
  String get time =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// Promemoria "solo quando serve": per oggi si salta l'avviso se hai già
/// registrato; i giorni dopo si programmano comunque e vengono riprogrammati
/// ogni volta che apri l'app o salvi qualcosa.
/// DA PROVARE SUL TELEFONO.
class Reminders extends ChangeNotifier {
  Reminders._();
  static final Reminders instance = Reminders._();
  static const _key = 'app_salute_reminders';

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  late final List<Reminder> items = [
    Reminder(
      1,
      'Nessun cibo registrato',
      "Non hai ancora inserito nulla oggi.",
      20,
      30,
      () => store.mealsOn(DateTime.now()).isNotEmpty,
    ),
    Reminder(
      2,
      'Nessun movimento',
      'Pochi passi finora: una camminata?',
      18,
      0,
      () => store.stepsOn(DateTime.now()) >= 5000,
    ),
    Reminder(
      3,
      'Registra la giornata',
      'Umore e note della sera.',
      22,
      0,
      () => store.moodOn(DateTime.now()) != null,
    ),
  ];

  bool get supported => !kIsWeb && Platform.isAndroid;

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw != null) {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      for (final r in items) {
        final e = m['${r.id}'] as Map<String, dynamic>?;
        if (e == null) continue;
        r.on = e['on'] as bool? ?? r.on;
        r.hour = e['h'] as int? ?? r.hour;
        r.minute = e['m'] as int? ?? r.minute;
      }
    }
    notifyListeners();
  }

  Future<void> save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      _key,
      jsonEncode({
        for (final r in items)
          '${r.id}': {'on': r.on, 'h': r.hour, 'm': r.minute},
      }),
    );
    notifyListeners();
    await reschedule();
  }

  Future<bool> _init() async {
    if (!supported) return false;
    if (_ready) return true;
    tzdata.initializeTimeZones();
    final info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();
    _ready = true;
    return true;
  }

  /// Cancella e riprogramma i prossimi 3 giorni.
  Future<void> reschedule() async {
    try {
      if (!await _init()) return;
      await _plugin.cancelAll();
      final now = tz.TZDateTime.now(tz.local);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'promemoria',
          'Promemoria',
          channelDescription: 'Avvisi solo quando serve',
          importance: Importance.defaultImportance,
        ),
      );
      for (final r in items.where((r) => r.on)) {
        for (var d = 0; d < 3; d++) {
          final t = tz.TZDateTime(
            tz.local,
            now.year,
            now.month,
            now.day + d,
            r.hour,
            r.minute,
          );
          if (!t.isAfter(now)) continue;
          if (d == 0 && r.alreadyDone()) continue;
          // Silenzioso 23:00-07:00
          if (t.hour >= 23 || t.hour < 7) continue;
          await _plugin.zonedSchedule(
            id: r.id * 10 + d,
            scheduledDate: t,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: r.title,
            body: r.body,
          );
        }
      }
      // Gare: 7 giorni prima (09:00), il giorno prima (18:00), la mattina (07:30)
      var n = 0;
      for (final race in store.races) {
        if (!race.remind || race.hasResult) continue;
        final day = race.date;
        final slots = [
          (-7, 9, 0, 'Tra una settimana: ${race.name}'),
          (-1, 18, 0, 'Domani: ${race.name}. Prepara tutto stasera.'),
          (0, 7, 30, 'Oggi si corre: ${race.name}. Buona gara!'),
        ];
        for (final (off, h, m, text) in slots) {
          final t = tz.TZDateTime(
            tz.local,
            day.year,
            day.month,
            day.day + off,
            h,
            m,
          );
          if (!t.isAfter(now) || n >= 30) continue;
          await _plugin.zonedSchedule(
            id: 1000 + n++,
            scheduledDate: t,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: 'Gara',
            body: text,
          );
        }
      }
    } catch (e) {
      debugPrint('Promemoria: $e');
    }
  }
}

final reminders = Reminders.instance;
