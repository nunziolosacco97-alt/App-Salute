import 'dart:async';

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Tracciamento GPS della corsa: distanza, tempo, passo.
/// DA PROVARE SUL TELEFONO (serve il GPS, non testabile nel container).
class RunTracker extends ChangeNotifier {
  StreamSubscription<Position>? _sub;
  Position? _last;
  final _sw = Stopwatch();
  double meters = 0;
  final List<Position> track = [];
  String? error;
  bool get running => _sw.isRunning;
  Duration get elapsed => _sw.elapsed;
  double get km => meters / 1000;

  /// Passo medio in minuti/km (0 se ancora ignoto).
  double get paceMinKm => km < 0.05 ? 0 : elapsed.inSeconds / 60 / km;

  String get paceText {
    final p = paceMinKm;
    if (p == 0 || p > 30) return "--'--\"";
    final m = p.floor();
    final s = ((p - m) * 60).round();
    return "$m'${s.toString().padLeft(2, '0')}\"";
  }

  Future<bool> start() async {
    try {
      return await _start();
    } catch (e) {
      error = 'GPS non disponibile';
      notifyListeners();
      return false;
    }
  }

  Future<bool> _start() async {
    error = null;
    if (!await Geolocator.isLocationServiceEnabled()) {
      error = 'GPS spento';
      notifyListeners();
      return false;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      error = 'Permesso posizione negato';
      notifyListeners();
      return false;
    }
    meters = 0;
    track.clear();
    _last = null;
    final LocationSettings settings = (!kIsWeb && Platform.isAndroid)
        ? AndroidSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 5,
            // Servizio in primo piano: continua a tracciare a schermo spento.
            foregroundNotificationConfig: const ForegroundNotificationConfig(
              notificationTitle: 'App Salute',
              notificationText: 'Corsa in registrazione',
              enableWakeLock: true,
            ),
          )
        : const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 5,
          );
    _sw
      ..reset()
      ..start();
    _sub = Geolocator.getPositionStream(locationSettings: settings).listen((p) {
      if (p.accuracy > 30) return; // scarta i punti imprecisi
      final l = _last;
      if (l != null) {
        meters += Geolocator.distanceBetween(
          l.latitude,
          l.longitude,
          p.latitude,
          p.longitude,
        );
      }
      _last = p;
      track.add(p);
      notifyListeners();
    });
    notifyListeners();
    return true;
  }

  void pause() {
    _sw.stop();
    _sub?.pause();
    notifyListeners();
  }

  void resume() {
    _last = null; // non contare la distanza percorsa in pausa
    _sw.start();
    _sub?.resume();
    notifyListeners();
  }

  void stop() {
    _sw.stop();
    _sub?.cancel();
    _sub = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
