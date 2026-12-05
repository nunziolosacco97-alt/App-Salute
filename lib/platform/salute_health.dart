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

  static const _types = [
    HealthDataType.STEPS,
    HealthDataType.WEIGHT,
    HealthDataType.WORKOUT,
    HealthDataType.HEART_RATE,
  ];

  String lastMessage = 'Mai sincronizzato';
  bool _configured = false;
  final Health _health = Health();

  bool get supported => !kIsWeb && Platform.isAndroid;

  Future<int?> _hr(DateTime a, DateTime b) async {
    try {
      final pts = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.HEART_RATE],
        startTime: a,
        endTime: b,
      );
      final vals = [
        for (final p in pts)
          if (p.value is NumericHealthValue)
            (p.value as NumericHealthValue).numericValue.toDouble(),
      ];
      if (vals.isEmpty) return null;
      return (vals.reduce((x, y) => x + y) / vals.length).round();
    } catch (_) {
      return null;
    }
  }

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
      // Primo collegamento reale: via i dati di esempio.
      if (store.demo) store.clearAll();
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
      var runs = 0, walks = 0;
      final wk = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.WORKOUT],
        startTime: now.subtract(const Duration(days: 90)),
        endTime: now,
      );
      for (final p in wk) {
        final v = p.value;
        if (v is! WorkoutHealthValue) continue;
        final isWalk =
            v.workoutActivityType == HealthWorkoutActivityType.WALKING;
        if (!isWalk &&
            v.workoutActivityType != HealthWorkoutActivityType.RUNNING) {
          continue;
        }
        final meters = v.totalDistance ?? 0;
        if (meters <= 0) continue;
        final km = v.totalDistanceUnit == HealthDataUnit.MILE
            ? meters * 1.609344
            : meters / 1000;
        final hr = await _hr(p.dateFrom, p.dateTo);
        final secs = p.dateTo.difference(p.dateFrom).inSeconds;
        final km2 = double.parse(km.toStringAsFixed(2));
        if (isWalk) {
          if (store.addWalk(
            WalkEntry(
              p.dateFrom,
              km2,
              secs,
              steps: v.totalSteps,
              avgHr: hr,
              kcal: v.totalEnergyBurned,
            ),
          )) {
            walks++;
          }
        } else if (store.addRun(
          RunEntry(p.dateFrom, km2, secs, hr, 'OnePlus Watch 3'),
        )) {
          runs++;
        }
      }
      lastMessage =
          'Sincronizzato: passi 14 giorni, $added nuovi pesi, $runs nuove corse, $walks camminate';
      return true;
    } catch (e) {
      lastMessage = 'Errore Health Connect: $e';
      return false;
    }
  }
}

final saluteHealth = SaluteHealth.instance;
