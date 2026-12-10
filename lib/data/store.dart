import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class WeightEntry {
  final DateTime at;
  final double kg;
  final String source; // 'Mi Scale 2' | 'A mano'
  const WeightEntry(this.at, this.kg, this.source);
  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    'kg': kg,
    'src': source,
  };
  factory WeightEntry.fromJson(Map<String, dynamic> j) => WeightEntry(
    DateTime.parse(j['at']),
    (j['kg'] as num).toDouble(),
    j['src'] ?? 'A mano',
  );
}

/// Una corsa (dall'orologio via Health Connect o dal GPS del telefono).
/// Un punto del tracciato GPS: posizione, metri percorsi e secondi di corsa
/// (in movimento, senza le pause) da quando è partita.
class TrackPoint {
  final double lat, lon, meters;
  final int sec;
  const TrackPoint(this.lat, this.lon, this.meters, this.sec);
  List<num> toJson() => [lat, lon, meters, sec];
  factory TrackPoint.fromJson(List j) => TrackPoint(
    (j[0] as num).toDouble(),
    (j[1] as num).toDouble(),
    (j[2] as num).toDouble(),
    (j[3] as num).toInt(),
  );
}

class RunEntry {
  final DateTime at;
  final double km;
  final int seconds;
  final int? avgHr;
  final String source; // 'OnePlus Watch 3' | 'GPS telefono'
  final List<TrackPoint>? track; // solo per le corse registrate con l'app
  const RunEntry(
    this.at,
    this.km,
    this.seconds,
    this.avgHr,
    this.source, {
    this.track,
  });
  double get paceMinKm => km <= 0 ? 0 : seconds / 60 / km;
  double get speedKmh => seconds <= 0 ? 0 : km / (seconds / 3600);
  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    'km': km,
    's': seconds,
    'hr': avgHr,
    'src': source,
    if (track != null) 'trk': track!.map((p) => p.toJson()).toList(),
  };
  factory RunEntry.fromJson(Map<String, dynamic> j) => RunEntry(
    DateTime.parse(j['at']),
    (j['km'] as num).toDouble(),
    j['s'],
    j['hr'],
    j['src'] ?? '',
    track: j['trk'] == null
        ? null
        : [for (final p in j['trk'] as List) TrackPoint.fromJson(p as List)],
  );
}

/// Una zona che dai un nome (es. "Piazza d'Armi"): un punto con un raggio.
/// I record della zona contano le corse che partono da qui dentro.
class Zone {
  final String id, name;
  final double lat, lon, radius; // gradi, gradi, metri
  final int distM; // distanza dei record della zona (m)
  const Zone(
    this.id,
    this.name,
    this.lat,
    this.lon,
    this.radius, {
    this.distM = 5000,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'lat': lat,
    'lon': lon,
    'r': radius,
    'd': distM,
  };
  factory Zone.fromJson(Map<String, dynamic> j) => Zone(
    j['id'],
    j['name'],
    (j['lat'] as num).toDouble(),
    (j['lon'] as num).toDouble(),
    (j['r'] as num).toDouble(),
    distM: j['d'] ?? 5000,
  );
}

/// Una gara in calendario, con l'eventuale risultato.
class Race {
  final String id, name, place;
  final DateTime date; // solo il giorno
  final double km;
  final String bib;
  final double cost;
  final int? goalSec, resultSec, resultPos, resultTotal;
  final bool remind;
  const Race(
    this.id,
    this.name,
    this.date,
    this.km, {
    this.place = '',
    this.bib = '',
    this.cost = 0,
    this.goalSec,
    this.remind = true,
    this.resultSec,
    this.resultPos,
    this.resultTotal,
  });
  bool get hasResult => resultSec != null;
  int daysLeft(DateTime now) => DateTime(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  Race withResult(int sec, int? pos, int? total) => Race(
    id,
    name,
    date,
    km,
    place: place,
    bib: bib,
    cost: cost,
    goalSec: goalSec,
    remind: remind,
    resultSec: sec,
    resultPos: pos,
    resultTotal: total,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'date': dayKey(date),
    'km': km,
    'place': place,
    'bib': bib,
    'cost': cost,
    'goal': goalSec,
    'remind': remind,
    'res': resultSec,
    'pos': resultPos,
    'tot': resultTotal,
  };
  factory Race.fromJson(Map<String, dynamic> j) => Race(
    j['id'],
    j['name'],
    DateTime.parse(j['date']),
    (j['km'] as num).toDouble(),
    place: j['place'] ?? '',
    bib: j['bib'] ?? '',
    cost: (j['cost'] as num? ?? 0).toDouble(),
    goalSec: j['goal'],
    remind: j['remind'] ?? true,
    resultSec: j['res'],
    resultPos: j['pos'],
    resultTotal: j['tot'],
  );
}

/// Una camminata registrata dall'orologio (Health Connect).
class WalkEntry {
  final DateTime at;
  final double km;
  final int seconds;
  final int? steps, avgHr, kcal;
  final String source;
  const WalkEntry(
    this.at,
    this.km,
    this.seconds, {
    this.steps,
    this.avgHr,
    this.kcal,
    this.source = 'OnePlus Watch 3',
  });
  double get paceMinKm => km <= 0 ? 0 : seconds / 60 / km;
  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    'km': km,
    's': seconds,
    'steps': steps,
    'hr': avgHr,
    'kcal': kcal,
    'src': source,
  };
  factory WalkEntry.fromJson(Map<String, dynamic> j) => WalkEntry(
    DateTime.parse(j['at']),
    (j['km'] as num).toDouble(),
    j['s'],
    steps: j['steps'],
    avgHr: j['hr'],
    kcal: j['kcal'],
    source: j['src'] ?? '',
  );
}

/// Un esercizio disponibile (plank, addominali…): a tempo o a ripetizioni.
class ExerciseDef {
  final String id, name;
  final bool timed;
  final int target; // secondi per serie (a tempo) oppure ripetizioni
  final int sets, rest; // numero di serie, secondi di riposo
  final bool countdown, alert;
  const ExerciseDef(
    this.id,
    this.name, {
    required this.timed,
    required this.target,
    this.sets = 3,
    this.rest = 45,
    this.countdown = true,
    this.alert = true,
  });
  String get targetLabel => timed ? fmtDur(target) : '$target rip.';
  String get planLabel =>
      sets == 1 ? targetLabel : '$sets × ${timed ? fmtDur(target) : target}';
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'timed': timed,
    'target': target,
    'sets': sets,
    'rest': rest,
    'cd': countdown,
    'alert': alert,
  };
  factory ExerciseDef.fromJson(Map<String, dynamic> j) => ExerciseDef(
    j['id'],
    j['name'],
    timed: j['timed'],
    target: j['target'],
    sets: j['sets'] ?? 3,
    rest: j['rest'] ?? 45,
    countdown: j['cd'] ?? true,
    alert: j['alert'] ?? true,
  );
}

/// Un esercizio fatto: il risultato di ogni serie (secondi o ripetizioni).
class ExerciseSession {
  final DateTime at;
  final String exId, name;
  final bool timed;
  final List<int> sets;
  final int seconds; // durata totale, riposi compresi
  const ExerciseSession(
    this.at,
    this.exId,
    this.name,
    this.timed,
    this.sets,
    this.seconds,
  );
  int get total => sets.fold(0, (a, b) => a + b);
  int get best => sets.isEmpty ? 0 : sets.reduce((a, b) => a > b ? a : b);

  /// Secondi di lavoro vero (per i minuti al giorno).
  int get activeSeconds => timed ? total : seconds;
  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    'ex': exId,
    'name': name,
    'timed': timed,
    'sets': sets,
    's': seconds,
  };
  factory ExerciseSession.fromJson(Map<String, dynamic> j) => ExerciseSession(
    DateTime.parse(j['at']),
    j['ex'],
    j['name'],
    j['timed'],
    List<int>.from(j['sets']),
    j['s'],
  );
}

class MealEntry {
  final DateTime at;
  final String slot; // Colazione, Pranzo, Cena, Merenda
  final String name;
  final int kcal;
  final double carbs, protein, fat;
  final int nova;
  const MealEntry(
    this.at,
    this.slot,
    this.name,
    this.kcal, {
    this.carbs = 0,
    this.protein = 0,
    this.fat = 0,
    this.nova = 1,
  });
  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    'slot': slot,
    'name': name,
    'kcal': kcal,
    'c': carbs,
    'p': protein,
    'f': fat,
    'nova': nova,
  };
  factory MealEntry.fromJson(Map<String, dynamic> j) => MealEntry(
    DateTime.parse(j['at']),
    j['slot'],
    j['name'],
    j['kcal'],
    carbs: (j['c'] as num).toDouble(),
    protein: (j['p'] as num).toDouble(),
    fat: (j['f'] as num).toDouble(),
    nova: j['nova'] ?? 1,
  );
}

class MoodEntry {
  final DateTime day;
  final int mood; // 0 Male .. 4 Top
  final List<String> feelings;
  final String note;
  const MoodEntry(this.day, this.mood, this.feelings, {this.note = ''});
  static const labels = ['Male', 'Così così', 'Sereno', 'Bene', 'Top'];
  String get label => labels[mood];
  Map<String, dynamic> toJson() => {
    'day': dayKey(day),
    'mood': mood,
    'feelings': feelings,
    'note': note,
  };
  factory MoodEntry.fromJson(Map<String, dynamic> j) => MoodEntry(
    DateTime.parse(j['day']),
    j['mood'],
    List<String>.from(j['feelings']),
    note: j['note'] ?? '',
  );
}

class Goal {
  final String id;
  String name,
      desc,
      category; // category: Sport, Cibo, Movimento, Benessere, Altro
  int icon; // indice in Goal.icons
  int perWeek; // 1..7 giorni a settimana
  bool auto;
  final Set<String> done; // giorni segnati a mano (dayKey)
  Goal(
    this.id,
    this.name,
    this.desc,
    this.category,
    this.icon,
    this.perWeek,
    this.auto, [
    Set<String>? done,
  ]) : done = done ?? {};

  /// Categorie per cui l'app sa calcolare da sola il giorno riuscito.
  static const autoCategories = {'Cibo', 'Movimento', 'Benessere'};
  bool get isAuto => auto && autoCategories.contains(category);
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'desc': desc,
    'cat': category,
    'icon': icon,
    'perWeek': perWeek,
    'auto': auto,
    'done': done.toList(),
  };
  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
    j['id'],
    j['name'],
    j['desc'],
    j['cat'],
    j['icon'],
    j['perWeek'],
    j['auto'],
    Set<String>.from(j['done']),
  );
}

/// Dati dell'app, salvati in locale. All'inizio contiene dati di esempio
/// (`demo`), che "Elimina tutti i dati" cancella.
class Store extends ChangeNotifier {
  Store._() {
    _seedDemo();
  }
  static final Store instance = Store._();

  static const slots = ['Colazione', 'Pranzo', 'Cena', 'Merenda'];
  static const slotShare = {
    'Colazione': .25,
    'Pranzo': .35,
    'Cena': .30,
    'Merenda': .10,
  };

  int kcalCeiling = 1800;
  int stepsGoal = 10000;
  double idealKg = 85;
  int heightCm = 185;
  double carbsGoal = 220, proteinGoal = 110, fatGoal = 60;
  bool demo = true;

  final List<WeightEntry> weights = [];
  final List<MealEntry> meals = [];
  final List<MoodEntry> moods = [];
  final Map<String, int> steps = {};
  final List<RunEntry> runs = [];
  final List<WalkEntry> walks = [];
  final List<Goal> goals = [];
  final List<ExerciseSession> sessions = [];
  final List<Zone> zones = [];
  final List<Race> races = [];
  final List<ExerciseDef> exercises = [...defaultExercises];
  int exerciseGoalMin = 10;

  DateTime get today => DateTime.now();

  // ------------------------------------------------------------ letture
  List<MealEntry> mealsOn(DateTime d) =>
      meals.where((m) => dayKey(m.at) == dayKey(d)).toList();
  int kcalOn(DateTime d, [String? slot]) =>
      mealsOn(d)
          .where((m) => slot == null || m.slot == slot)
          .fold(0, (a, m) => a + m.kcal);
  int slotGoal(String slot) => (kcalCeiling * slotShare[slot]!).round();
  double sumOn(DateTime d, double Function(MealEntry) f) =>
      mealsOn(d).fold(0.0, (a, m) => a + f(m));

  WeightEntry? get lastWeight => weights.isEmpty ? null : weights.last;
  double get weightNow => lastWeight?.kg ?? 0;
  double get toIdeal => weightNow - idealKg;
  double get bmi => weightNow / ((heightCm / 100) * (heightCm / 100));

  MoodEntry? moodOn(DateTime d) {
    for (final m in moods.reversed) {
      if (dayKey(m.day) == dayKey(d)) return m;
    }
    return null;
  }

  int stepsOn(DateTime d) => steps[dayKey(d)] ?? 0;

  /// Stime dai passi (passo ≈ 41,5% dell'altezza; ~0,0005 kcal per passo e per kg).
  double kmFromSteps(int n) => n * heightCm * 0.415 / 100000;
  int kcalFromSteps(int n) => (n * 0.0005 * weightNow).round();

  double runKmOn(DateTime d) => runs
      .where((r) => dayKey(r.at) == dayKey(d))
      .fold(0.0, (a, r) => a + r.km);

  /// Lunedì–domenica della settimana di [d].
  List<DateTime> weekOf(DateTime d) {
    final mon = DateTime(
      d.year,
      d.month,
      d.day,
    ).subtract(Duration(days: d.weekday - 1));
    return [for (var i = 0; i < 7; i++) mon.add(Duration(days: i))];
  }

  /// 0 = nel tetto, 1 = cheat day (entro +300), 2 = oltre, null = niente registrato.
  int? dietState(DateTime d) {
    final k = kcalOn(d);
    if (k == 0) return null;
    if (k <= kcalCeiling) return 0;
    return k <= kcalCeiling + 300 ? 1 : 2;
  }

  /// Quota di kcal per gruppo NOVA (1..4) in un giorno, in percentuale.
  Map<int, int> novaPercent(DateTime d) {
    final tot = kcalOn(d);
    final r = {1: 0, 2: 0, 3: 0, 4: 0};
    if (tot == 0) return r;
    for (final m in mealsOn(d)) {
      r[m.nova.clamp(1, 4)] = r[m.nova.clamp(1, 4)]! + m.kcal;
    }
    return r.map((k, v) => MapEntry(k, (v * 100 / tot).round()));
  }

  int? moodValue(DateTime d) => moodOn(d)?.mood;

  /// Media dell'umore (0..4) sui giorni dati che hanno una registrazione.
  double? avgMood(Iterable<DateTime> days) {
    final v = [
      for (final d in days)
        if (moodValue(d) != null) moodValue(d)!,
    ];
    return v.isEmpty ? null : v.reduce((a, b) => a + b) / v.length;
  }

  static String moodLabelFor(double? v) =>
      v == null ? '—' : MoodEntry.labels[v.round().clamp(0, 4)];

  /// Sentimenti più frequenti nei giorni dati, dal più al meno usato.
  List<MapEntry<String, int>> topFeelings(
    Iterable<DateTime> days, {
    int n = 3,
  }) {
    final c = <String, int>{};
    for (final d in days) {
      for (final f in moodOn(d)?.feelings ?? <String>[]) {
        c[f] = (c[f] ?? 0) + 1;
      }
    }
    final l = c.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return l.take(n).toList();
  }

  List<DateTime> monthDays(DateTime m) {
    final n = DateTime(m.year, m.month + 1, 0).day;
    return [for (var i = 1; i <= n; i++) DateTime(m.year, m.month, i)];
  }

  bool stepsGoalMet(DateTime d) => stepsOn(d) >= stepsGoal;

  bool hasNova4(DateTime d) => mealsOn(d).any((m) => m.nova == 4);

  /// Media di una grandezza sui giorni della settimana che hanno pasti.
  double weekAvg(DateTime d, double Function(MealEntry) f) {
    final days = weekOf(d).where((x) => mealsOn(x).isNotEmpty).toList();
    if (days.isEmpty) return 0;
    return days.fold(0.0, (a, x) => a + sumOn(x, f)) / days.length;
  }

  int dietOkDays(DateTime d) =>
      weekOf(d).where((x) => dietState(x) == 0 && !hasNova4(x)).length;

  // ------------------------------------------------------------ obiettivi
  bool goalDoneOn(Goal g, DateTime d) {
    if (g.isAuto) {
      return switch (g.category) {
        'Cibo' => dietState(d) == 0 && !hasNova4(d),
        'Movimento' => stepsOn(d) > 0 && stepsGoalMet(d),
        _ => moodValue(d) != null,
      };
    }
    return g.done.contains(dayKey(d));
  }

  int goalWeekDone(Goal g, DateTime d) =>
      weekOf(d).where((x) => goalDoneOn(g, x)).length;

  /// Giorni di fila fino a oggi (oggi non ancora fatto non interrompe la serie).
  int goalStreak(Goal g) {
    var n = 0;
    var d = DateTime(today.year, today.month, today.day);
    if (!goalDoneOn(g, d)) d = d.subtract(const Duration(days: 1));
    while (goalDoneOn(g, d) && n < 400) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  int goalBestStreak(Goal g) {
    var best = 0, cur = 0;
    final t = DateTime(today.year, today.month, today.day);
    for (var i = 400; i >= 0; i--) {
      if (goalDoneOn(g, t.subtract(Duration(days: i)))) {
        cur++;
        if (cur > best) best = cur;
      } else {
        cur = 0;
      }
    }
    return best;
  }

  void toggleGoalDay(Goal g, DateTime d) {
    if (g.isAuto) return;
    final k = dayKey(d);
    g.done.contains(k) ? g.done.remove(k) : g.done.add(k);
    _changed();
  }

  void saveGoal(Goal g) {
    final i = goals.indexWhere((x) => x.id == g.id);
    i < 0 ? goals.add(g) : goals[i] = g;
    _changed();
  }

  void deleteGoal(Goal g) {
    goals.removeWhere((x) => x.id == g.id);
    _changed();
  }

  // ------------------------------------------------------------ scritture
  void addWeight(double kg, {String source = 'A mano'}) {
    weights.add(WeightEntry(DateTime.now(), kg, source));
    weights.sort((a, b) => a.at.compareTo(b.at));
    _changed();
  }

  /// Peso importato da fuori (Health Connect): salta i duplicati.
  bool importWeight(DateTime at, double kg, String source) {
    if (weights.any((w) => w.at == at)) return false;
    weights.add(WeightEntry(at, kg, source));
    weights.sort((a, b) => a.at.compareTo(b.at));
    _changed();
    return true;
  }

  bool addWalk(WalkEntry w) {
    if (walks.any((x) => x.at.difference(w.at).inMinutes.abs() < 2)) {
      return false;
    }
    walks.add(w);
    walks.sort((a, b) => b.at.compareTo(a.at));
    _changed();
    return true;
  }

  /// Corsa importata o registrata: salta i duplicati (stesso inizio).
  bool addRun(RunEntry r) {
    if (runs.any((x) => x.at.difference(r.at).inMinutes.abs() < 2)) {
      return false;
    }
    runs.add(r);
    runs.sort((a, b) => b.at.compareTo(a.at));
    _changed();
    return true;
  }

  // ------------------------------------------------------------ zone e gare
  void saveZone(Zone z) {
    final i = zones.indexWhere((e) => e.id == z.id);
    i >= 0 ? zones[i] = z : zones.add(z);
    _changed();
  }

  void deleteZone(String id) {
    zones.removeWhere((e) => e.id == id);
    _changed();
  }

  void saveRace(Race r) {
    final i = races.indexWhere((e) => e.id == r.id);
    i >= 0 ? races[i] = r : races.add(r);
    races.sort((a, b) => a.date.compareTo(b.date));
    _changed();
  }

  void deleteRace(String id) {
    races.removeWhere((e) => e.id == id);
    _changed();
  }

  /// La prossima gara non ancora corsa (oggi compreso).
  Race? get nextRace {
    final now = DateTime.now();
    for (final r in races) {
      if (!r.hasResult && r.daysLeft(now) >= 0) return r;
    }
    return null;
  }

  // ------------------------------------------------------------ esercizi
  ExerciseDef? exerciseById(String id) {
    for (final e in exercises) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<ExerciseSession> sessionsOn(DateTime d) =>
      sessions.where((e) => dayKey(e.at) == dayKey(d)).toList();

  int exerciseSecondsOn(DateTime d) =>
      sessionsOn(d).fold(0, (a, e) => a + e.activeSeconds);

  /// L'ultima sessione di un esercizio, prima di [before] se indicato.
  ExerciseSession? lastSession(String id, {DateTime? before}) {
    ExerciseSession? r;
    for (final e in sessions) {
      if (e.exId != id) continue;
      if (before != null && !e.at.isBefore(before)) continue;
      if (r == null || e.at.isAfter(r.at)) r = e;
    }
    return r;
  }

  /// Il valore migliore di una serie (secondi o ripetizioni), 0 se nessuno.
  int recordFor(String id) => sessions
      .where((e) => e.exId == id)
      .fold(0, (a, e) => a > e.best ? a : e.best);

  void addSession(ExerciseSession s) {
    sessions.add(s);
    sessions.sort((a, b) => b.at.compareTo(a.at));
    _changed();
  }

  void saveExercise(ExerciseDef d) {
    final i = exercises.indexWhere((e) => e.id == d.id);
    if (i >= 0) {
      exercises[i] = d;
    } else {
      exercises.add(d);
    }
    _changed();
  }

  void deleteExercise(String id) {
    exercises.removeWhere((e) => e.id == id);
    _changed();
  }

  void setExerciseGoal(int min) {
    exerciseGoalMin = min;
    _changed();
  }

  void setSteps(DateTime d, int n) {
    if (steps[dayKey(d)] == n) return;
    steps[dayKey(d)] = n;
    _changed();
  }

  void addMeal(MealEntry m) {
    meals.add(m);
    _changed();
  }

  void setMood(MoodEntry m) {
    moods.removeWhere((e) => dayKey(e.day) == dayKey(m.day));
    moods.add(m);
    _changed();
  }

  void setIdeal(double kg, {int? height}) {
    idealKg = kg;
    if (height != null) heightCm = height;
    _changed();
  }

  void clearAll() {
    weights.clear();
    meals.clear();
    moods.clear();
    steps.clear();
    goals.clear();
    runs.clear();
    walks.clear();
    sessions.clear();
    zones.clear();
    races.clear();
    demo = false;
    _changed();
  }

  void _changed() {
    demo = false;
    notifyListeners();
    _save();
  }

  // ------------------------------------------------------------ salvataggio
  static const _key = 'app_salute_v1';

  Map<String, dynamic> toJson() => {
    'ceiling': kcalCeiling,
    'goal': stepsGoal,
    'ideal': idealKg,
    'height': heightCm,
    'weights': weights.map((e) => e.toJson()).toList(),
    'meals': meals.map((e) => e.toJson()).toList(),
    'moods': moods.map((e) => e.toJson()).toList(),
    'steps': steps,
    'goals': goals.map((e) => e.toJson()).toList(),
    'runs': runs.map((e) => e.toJson()).toList(),
    'walks': walks.map((e) => e.toJson()).toList(),
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'exGoal': exerciseGoalMin,
    'zones': zones.map((e) => e.toJson()).toList(),
    'races': races.map((e) => e.toJson()).toList(),
  };

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key, jsonEncode(toJson()));
    } catch (_) {}
  }

  /// Carica i dati salvati; se non ce ne sono restano quelli di esempio.
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(_key);
      if (s == null) return;
      importJson(s, save: false);
    } catch (_) {}
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  String exportCsv() {
    final b = StringBuffer('tipo,data,voce,valore,unita,note\n');
    String q(String v) => '"${v.replaceAll('"', '""')}"';
    for (final w in weights) {
      b.writeln('peso,${w.at.toIso8601String()},${q(w.source)},${w.kg},kg,');
    }
    for (final m in meals) {
      b.writeln(
        'pasto,${m.at.toIso8601String()},${q('${m.slot}: ${m.name}')},${m.kcal},kcal,'
        '${q('carb ${m.carbs.round()} g · prot ${m.protein.round()} g · grassi ${m.fat.round()} g · NOVA ${m.nova}')}',
      );
    }
    for (final m in moods) {
      b.writeln(
        'umore,${dayKey(m.day)},${q(m.label)},${m.mood},,${q(m.feelings.join(' · '))}',
      );
    }
    steps.forEach((d, n) => b.writeln('passi,$d,,$n,passi,'));
    return b.toString();
  }

  /// Sostituisce i dati con quelli di un backup JSON. Lancia se non è valido.
  void importJson(String text, {bool save = true}) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    final w = (j['weights'] as List)
        .map((e) => WeightEntry.fromJson(e))
        .toList();
    final m = (j['meals'] as List).map((e) => MealEntry.fromJson(e)).toList();
    final mo = (j['moods'] as List).map((e) => MoodEntry.fromJson(e)).toList();
    final st = Map<String, int>.from(j['steps']);
    kcalCeiling = j['ceiling'];
    stepsGoal = j['goal'];
    idealKg = (j['ideal'] as num).toDouble();
    heightCm = j['height'];
    weights
      ..clear()
      ..addAll(w);
    meals
      ..clear()
      ..addAll(m);
    moods
      ..clear()
      ..addAll(mo);
    final gl = ((j['goals'] ?? []) as List)
        .map((e) => Goal.fromJson(e))
        .toList();
    steps
      ..clear()
      ..addAll(st);
    walks
      ..clear()
      ..addAll(((j['walks'] ?? []) as List).map((e) => WalkEntry.fromJson(e)));
    runs
      ..clear()
      ..addAll(((j['runs'] ?? []) as List).map((e) => RunEntry.fromJson(e)));
    goals
      ..clear()
      ..addAll(gl);
    sessions
      ..clear()
      ..addAll(
        ((j['sessions'] ?? []) as List).map((e) => ExerciseSession.fromJson(e)),
      );
    final ex = ((j['exercises'] ?? []) as List)
        .map((e) => ExerciseDef.fromJson(e))
        .toList();
    exercises
      ..clear()
      ..addAll(ex.isEmpty ? defaultExercises : ex);
    exerciseGoalMin = j['exGoal'] ?? 10;
    zones
      ..clear()
      ..addAll(((j['zones'] ?? []) as List).map((e) => Zone.fromJson(e)));
    races
      ..clear()
      ..addAll(((j['races'] ?? []) as List).map((e) => Race.fromJson(e)));
    demo = false;
    notifyListeners();
    if (save) _save();
  }

  void _seedDemo() {
    final now = DateTime.now();
    final d0 = DateTime(now.year, now.month, now.day);
    const series = [
      114.8,
      114.6,
      114.4,
      114.1,
      113.8,
      113.0,
      112.8,
      112.0,
      111.5,
      110.8,
    ];
    for (var i = 0; i < series.length; i++) {
      weights.add(
        WeightEntry(
          d0
              .subtract(Duration(days: 7 * (series.length - i) + 2))
              .add(const Duration(hours: 7)),
          series[i],
          'Mi Scale 2',
        ),
      );
    }
    weights.add(
      WeightEntry(
        d0.subtract(const Duration(days: 4, hours: -7)),
        110.8,
        'Mi Scale 2',
      ),
    );
    weights.add(
      WeightEntry(
        d0.subtract(const Duration(days: 2, hours: -7)),
        110.7,
        'Mi Scale 2',
      ),
    );
    weights.add(
      WeightEntry(
        d0.add(const Duration(hours: 7, minutes: 12)),
        110.5,
        'Mi Scale 2',
      ),
    );
    weights.sort((a, b) => a.at.compareTo(b.at));
    meals.addAll([
      MealEntry(
        d0.add(const Duration(hours: 8)),
        'Colazione',
        'Yogurt e cereali',
        342,
        carbs: 48,
        protein: 14,
        fat: 9,
        nova: 3,
      ),
      MealEntry(
        d0.add(const Duration(hours: 13)),
        'Pranzo',
        'Pollo e riso',
        570,
        carbs: 52,
        protein: 40,
        fat: 16,
        nova: 1,
      ),
      MealEntry(
        d0.add(const Duration(hours: 17)),
        'Merenda',
        'Mela',
        60,
        carbs: 8,
        protein: 4,
        fat: 4,
        nova: 1,
      ),
    ]);
    const past = [1718, 1790, 1760, 2100, 1780, 1700];
    for (var i = 0; i < past.length; i++) {
      meals.add(
        MealEntry(
          d0.subtract(Duration(days: i + 1)).add(const Duration(hours: 13)),
          'Pranzo',
          'Giornata di esempio',
          past[i],
          carbs: past[i] * .11,
          protein: past[i] * .057,
          fat: past[i] * .031,
        ),
      );
    }
    const pm = [3, 2, 2, 1, 2, 3];
    const ps = [10200, 9300, 12000, 6400, 10500, 8800];
    const pf = [
      ['Motivato', 'Grato'],
      ['Grato'],
      ['Motivato'],
      ['Stanco'],
      ['Motivato', 'Calmo'],
      ['Grato'],
    ];
    for (var i = 0; i < pm.length; i++) {
      final d = d0.subtract(Duration(days: i + 1));
      moods.add(MoodEntry(d, pm[i], List<String>.from(pf[i])));
      steps[dayKey(d)] = ps[i];
    }
    moods.add(MoodEntry(d0, 2, ['Motivato', 'Grato']));
    goals.addAll([
      Goal(
        'g1',
        'Corsa',
        '3 uscite a settimana verso la mezza',
        'Sport',
        0,
        3,
        false,
        {
          dayKey(d0.subtract(const Duration(days: 2))),
          dayKey(d0.subtract(const Duration(days: 4))),
        },
      ),
      Goal(
        'g2',
        'Dieta nel tetto',
        'Tetto kcal e niente NOVA 4',
        'Cibo',
        1,
        5,
        true,
      ),
      Goal(
        'g3',
        '10.000 passi',
        'Obiettivo giornaliero',
        'Movimento',
        3,
        7,
        true,
      ),
    ]);
    steps[dayKey(d0)] = 7842;
    walks
      ..add(
        WalkEntry(
          DateTime(d0.year, d0.month, d0.day, 17, 42),
          3.84,
          2300,
          steps: 5140,
          avgHr: 108,
          kcal: 196,
        ),
      )
      ..add(
        WalkEntry(
          DateTime(d0.year, d0.month, d0.day - 1, 12, 10),
          2.31,
          1450,
          steps: 3120,
          avgHr: 104,
          kcal: 120,
        ),
      );
    for (final (daysAgo, km, sec, hr) in [
      (2, 6.02, 1934, 158),
      (8, 11.02, 3580, 162),
      (10, 8.40, 2770, 155),
      (13, 5.10, 1625, 160),
      (17, 14.20, 4780, 157),
    ]) {
      runs.add(
        RunEntry(
          DateTime(d0.year, d0.month, d0.day - daysAgo, 7, 30),
          km,
          sec,
          hr,
          'OnePlus Watch 3',
        ),
      );
    }
  }
}

final store = Store.instance;

const defaultExercises = [
  ExerciseDef('plank', 'Plank', timed: true, target: 90, sets: 3, rest: 45),
  ExerciseDef('addominali', 'Addominali', timed: false, target: 20),
  ExerciseDef('flessioni', 'Flessioni', timed: false, target: 12),
  ExerciseDef('squat', 'Squat', timed: false, target: 15),
  ExerciseDef(
    'stretching',
    'Stretching',
    timed: true,
    target: 600,
    sets: 1,
    rest: 0,
  ),
];

/// 1800 → "1.800" (punto per le migliaia, come nel resto dell'app).
String fmtInt(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return (n < 0 ? '−' : '') + b.toString();
}

String fmtDur(int sec) {
  final h = sec ~/ 3600, m = (sec % 3600) ~/ 60, s = sec % 60;
  final mm = m.toString().padLeft(2, '0'), ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$m:$ss';
}

String fmtPace(double minKm) {
  if (minKm <= 0) return "--'--\"";
  final m = minKm.floor();
  final s = ((minKm - m) * 60).round();
  return "$m'${s.toString().padLeft(2, '0')}\"";
}

String fmtKg(double kg) => kg.toStringAsFixed(1);

const _dow = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];
const _mon = [
  'gen',
  'feb',
  'mar',
  'apr',
  'mag',
  'giu',
  'lug',
  'ago',
  'set',
  'ott',
  'nov',
  'dic',
];

String fmtHeader(DateTime d) =>
    '${_dow[d.weekday - 1]} ${d.day} ${_mon[d.month - 1]}'.toUpperCase();
String fmtShort(DateTime d) => '${d.day} ${_mon[d.month - 1]}';
String fmtWhen(DateTime d) =>
    '${_dow[d.weekday - 1]} ${d.day} ${_mon[d.month - 1]} · ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
