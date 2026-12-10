import 'package:geolocator/geolocator.dart';

/// La posizione attuale, per salvare una zona. Se non riesce, [error] dice
/// perché. DA PROVARE SUL TELEFONO.
class HerePosition {
  final double? lat, lon, accuracy;
  final String? error;
  const HerePosition.ok(this.lat, this.lon, this.accuracy) : error = null;
  const HerePosition.fail(this.error) : lat = null, lon = null, accuracy = null;
}

Future<HerePosition> positionHere() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const HerePosition.fail('GPS spento');
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      return const HerePosition.fail('Permesso posizione negato');
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return HerePosition.ok(p.latitude, p.longitude, p.accuracy);
  } catch (_) {
    return const HerePosition.fail('Posizione non disponibile');
  }
}
