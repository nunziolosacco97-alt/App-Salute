import 'dart:math' as math;

import 'store.dart';

/// Distanze dei record, con il nome da mostrare.
class RecDist {
  final String name;
  final double meters;
  const RecDist(this.name, this.meters);
}

const recordDistances = [
  RecDist('1 km', 1000),
  RecDist('1 miglio', 1609.344),
  RecDist('5 km', 5000),
  RecDist('10 km', 10000),
  RecDist('10 miglia', 16093.44),
  RecDist('21,1 km', 21097.5),
  RecDist('42,2 km', 42195),
];

/// Un tempo ottenuto su una distanza, in una certa corsa.
class Effort {
  final int seconds;
  final RunEntry run;
  const Effort(this.seconds, this.run);
  double paceMinKm(double meters) => seconds / 60 / (meters / 1000);
}

/// Distanza in metri tra due coordinate.
double geoMeters(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}

bool inZone(Zone z, double lat, double lon) =>
    geoMeters(z.lat, z.lon, lat, lon) <= z.radius;

/// Il tempo migliore su [meters] dentro il tracciato (finestra scorrevole con
/// interpolazione). Con [startOk] si considerano solo le finestre che partono
/// da un punto che lo soddisfa. Null se il tracciato è troppo corto.
double? bestWindow(
  List<TrackPoint> t,
  double meters, {
  bool Function(TrackPoint start)? startOk,
}) {
  if (t.length < 2 || t.last.meters - t.first.meters < meters) return null;
  double? best;
  var j = 1;
  for (var i = 0; i < t.length - 1; i++) {
    if (startOk != null && !startOk(t[i])) continue;
    if (j <= i) j = i + 1;
    final target = t[i].meters + meters;
    while (j < t.length && t[j].meters < target) {
      j++;
    }
    if (j >= t.length) break;
    final a = t[j - 1], b = t[j];
    final span = b.meters - a.meters;
    final f = span <= 0 ? 0.0 : (target - a.meters) / span;
    final tEnd = a.sec + f * (b.sec - a.sec);
    final dt = tEnd - t[i].sec;
    if (dt > 0 && (best == null || dt < best)) best = dt;
  }
  return best;
}

/// Il tempo di una corsa su [meters]: dal tracciato se c'è, altrimenti,
/// solo se la corsa è lunga quanto la distanza (fino al 4% in più), dalla
/// corsa intera riportata a [meters].
Effort? effortOf(RunEntry r, double meters, {Zone? zone}) {
  final t = r.track;
  if (t != null && t.length >= 2) {
    final s = bestWindow(
      t,
      meters,
      startOk: zone == null ? null : (p) => inZone(zone, p.lat, p.lon),
    );
    return s == null ? null : Effort(s.round(), r);
  }
  if (zone != null) return null; // senza tracciato non so dov'è passata
  final m = r.km * 1000;
  if (m >= meters && m <= meters * 1.04 && r.seconds > 0) {
    return Effort((r.seconds * meters / m).round(), r);
  }
  return null;
}

/// I [n] migliori tempi su [meters] (uno per corsa), dal più veloce.
List<Effort> topEfforts(
  Iterable<RunEntry> runs,
  double meters, {
  int n = 3,
  Zone? zone,
  DateTime? since,
}) {
  final list = <Effort>[];
  for (final r in runs) {
    if (since != null && r.at.isBefore(since)) continue;
    final e = effortOf(r, meters, zone: zone);
    if (e != null) list.add(e);
  }
  list.sort((a, b) => a.seconds.compareTo(b.seconds));
  return list.take(n).toList();
}

/// Quante corse sono partite dentro la zona (solo con tracciato).
int runsInZone(Iterable<RunEntry> runs, Zone z) => runs.where((r) {
  final t = r.track;
  return t != null && t.isNotEmpty && inZone(z, t.first.lat, t.first.lon);
}).length;

/// Tempi di ogni chilometro intero (dal tracciato). Vuota senza tracciato.
List<int> splitsKm(RunEntry r) {
  final t = r.track;
  if (t == null || t.length < 2) return const [];
  final out = <int>[];
  var prev = 0.0;
  var j = 1;
  for (var km = 1; km * 1000 <= t.last.meters; km++) {
    final target = km * 1000.0;
    while (j < t.length && t[j].meters < target) {
      j++;
    }
    if (j >= t.length) break;
    final a = t[j - 1], b = t[j];
    final span = b.meters - a.meters;
    final f = span <= 0 ? 0.0 : (target - a.meters) / span;
    final at = a.sec + f * (b.sec - a.sec);
    out.add((at - prev).round());
    prev = at;
  }
  return out;
}

// ---------------------------------------------------------------- RIEPILOGHI
enum Period { settimana, mese, anno }

/// Totali di un gruppo di corse.
class Summary {
  final double km;
  final int runs, seconds;
  final double longest;
  const Summary(this.km, this.runs, this.seconds, this.longest);
  double get paceMinKm => km <= 0 ? 0 : seconds / 60 / km;
  double get speedKmh => seconds <= 0 ? 0 : km / (seconds / 3600);
  double get kmPerRun => runs == 0 ? 0 : km / runs;
}

Summary summarize(Iterable<RunEntry> runs) {
  var km = 0.0, longest = 0.0;
  var secs = 0, n = 0;
  for (final r in runs) {
    km += r.km;
    secs += r.seconds;
    n++;
    if (r.km > longest) longest = r.km;
  }
  return Summary(km, n, secs, longest);
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// L'inizio (incluso) e la fine (esclusa) del periodo, [back] periodi fa.
(DateTime, DateTime) periodRange(Period p, DateTime now, {int back = 0}) {
  final today = _day(now);
  switch (p) {
    case Period.settimana:
      final start = today.subtract(
        Duration(days: today.weekday - 1 + 7 * back),
      );
      return (start, start.add(const Duration(days: 7)));
    case Period.mese:
      return (
        DateTime(today.year, today.month - back),
        DateTime(today.year, today.month - back + 1),
      );
    case Period.anno:
      return (DateTime(today.year - back), DateTime(today.year - back + 1));
  }
}

Iterable<RunEntry> runsIn(Iterable<RunEntry> runs, (DateTime, DateTime) r) =>
    runs.where((e) => !e.at.isBefore(r.$1) && e.at.isBefore(r.$2));

/// Km per giorno (settimana), per settimana (mese) o per mese (anno).
(List<double>, List<String>) kmBars(
  Iterable<RunEntry> runs,
  Period p,
  DateTime now,
) {
  const dow = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
  const mon = ['G', 'F', 'M', 'A', 'M', 'G', 'L', 'A', 'S', 'O', 'N', 'D'];
  final range = periodRange(p, now);
  final inRange = runsIn(runs, range).toList();
  switch (p) {
    case Period.settimana:
      final v = List.filled(7, 0.0);
      for (final r in inRange) {
        v[r.at.weekday - 1] += r.km;
      }
      return (v, dow);
    case Period.mese:
      final nWeeks = (range.$2.difference(range.$1).inDays / 7).ceil();
      final v = List.filled(nWeeks, 0.0);
      for (final r in inRange) {
        v[(r.at.day - 1) ~/ 7] += r.km;
      }
      return (v, [for (var i = 0; i < nWeeks; i++) 'S${i + 1}']);
    case Period.anno:
      final v = List.filled(12, 0.0);
      for (final r in inRange) {
        v[r.at.month - 1] += r.km;
      }
      return (v, mon);
  }
}

/// Passo medio (min/km) degli ultimi [n] periodi, dal più vecchio; 0 se
/// il periodo non ha corse. Settimana: per settimana; mese e anno: per mese.
List<double> paceTrend(
  Iterable<RunEntry> runs,
  Period p,
  DateTime now, {
  int n = 6,
}) {
  final unit = p == Period.settimana ? Period.settimana : Period.mese;
  return [
    for (var b = n - 1; b >= 0; b--)
      summarize(runsIn(runs, periodRange(unit, now, back: b))).paceMinKm,
  ];
}
