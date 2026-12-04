import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import '../data/store.dart';

/// Lettura di passi e peso (Mi Scale 2) da Health Connect.
/// Funziona solo su Android; altrove (desktop, test) non fa nulla.
/// DA PROVARE SUL TELEFONO: non si può compilare né testare nel container.
class SaluteHealth {
  SaluteHealth._();
  static final SaluteHealth instance = SaluteHealth._();

  static const _types = [HealthDataType.STEPS, HealthDataType.WEIGHT];

  String lastMessage = 'Mai sincronizzato';
  bool _configured = false;
  final Health _health = Health();

  bool get supported => !kIsWeb && Platform.isAndroid;

  /// Chiede i permessi (se servono) e scarica gli ultimi 14 giorni.
  /// Ritorna true se ha letto qualcosa.
  Future<bool> sync() async {
    if (!supported) {
      lastMessage = 'Health Connect non disponibile su questo dispositivo';
      return false;
    }
    try {
      if (!_configured) {
        await _health.configure();
        _configured = true;
      }
      final ok = await _health.requestAuthorization(_types);
      if (!ok) {
        lastMessage = 'Permessi negati';
        return false;
      }
      final now = DateTime.now();
      for (var i = 0; i < 14; i++) {
        final day = DateTime(now.year, now.month, now.day - i);
        final end = i == 0 ? now : day.add(const Duration(days: 1));
        final n = await _health.getTotalStepsInInterval(day, end);
        store.setSteps(day, n);
      }
      final pts = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.WEIGHT],
        startTime: now.subtract(const Duration(days: 60)),
        endTime: now,
      );
      var added = 0;
      for (final p in pts) {
        final v = p.value;
        if (v is NumericHealthValue &&
            store.importWeight(
              p.dateFrom,
              double.parse(v.numericValue.toStringAsFixed(1)),
              'Mi Scale 2',
            )) {
          added++;
        }
      }
      lastMessage = 'Sincronizzato: passi 14 giorni, $added nuovi pesi';
      return true;
    } catch (e) {
      lastMessage = 'Errore Health Connect: $e';
      return false;
    }
  }
}

final saluteHealth = SaluteHealth.instance;
