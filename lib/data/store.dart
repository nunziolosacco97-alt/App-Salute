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

  // ------------------------------------------------------------ scritture
  void addWeight(double kg, {String source = 'A mano'}) {
    weights.add(WeightEntry(DateTime.now(), kg, source));
    weights.sort((a, b) => a.at.compareTo(b.at));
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

  void setIdeal(double kg) {
    idealKg = kg;
    _changed();
  }

  void clearAll() {
    weights.clear();
    meals.clear();
    moods.clear();
    steps.clear();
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
      final j = jsonDecode(s) as Map<String, dynamic>;
      kcalCeiling = j['ceiling'];
      stepsGoal = j['goal'];
      idealKg = (j['ideal'] as num).toDouble();
      heightCm = j['height'];
      weights
        ..clear()
        ..addAll((j['weights'] as List).map((e) => WeightEntry.fromJson(e)));
      meals
        ..clear()
        ..addAll((j['meals'] as List).map((e) => MealEntry.fromJson(e)));
      moods
        ..clear()
        ..addAll((j['moods'] as List).map((e) => MoodEntry.fromJson(e)));
      steps
        ..clear()
        ..addAll(Map<String, int>.from(j['steps']));
      demo = false;
      notifyListeners();
    } catch (_) {}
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
    moods.add(MoodEntry(d0, 2, ['Motivato', 'Grato']));
    steps[dayKey(d0)] = 7842;
  }
}

final store = Store.instance;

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

String fmtShort(DateTime d) => '${d.day} ${_mon[d.month - 1]}';
String fmtWhen(DateTime d) =>
    '${_dow[d.weekday - 1]} ${d.day} ${_mon[d.month - 1]} · ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
