import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import 'storage.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

// Export the new models from their respective files
export 'pages/nutrition_page.dart' show NutritionModel, NutritionEntry;
export 'pages/sleep_page.dart' show SleepModel, SleepEntry;

String _todayKey() {
  final now = DateTime.now();
  return DateFormat('yyyy-MM-dd').format(now);
}

class StepsModel extends ChangeNotifier {
  static const String _storageKeyPrefix = 'steps_';
  int stepsToday = 0;
  int dailyGoal = 8000;
  static const String _goalKey = 'steps_goal';
  // Motion settings
  static const String _motionEnabledKey = 'motion_enabled';
  static const String _motionSensitivityKey = 'motion_sensitivity';
  bool motionEnabled = true;
  double motionSensitivity = 18.0; // threshold delta
  Stream<StepCount>? _stepStream;
  DateTime? _todayDate;
  StreamSubscription<AccelerometerEvent>? _accelSub;

  Future<void> initialize() async {
    await _loadPersisted();
    await _ensurePermissions();
    _listenToPedometer();
  }

  Future<void> _loadPersisted() async {
    final key = _storageKeyPrefix + _todayKey();
    stepsToday = await AppStorage.getInt(key) ?? 0;
    dailyGoal = await AppStorage.getInt(_goalKey) ?? dailyGoal;
    motionEnabled = (await AppStorage.getInt(_motionEnabledKey)) != 0;
    final sens = await AppStorage.getString(_motionSensitivityKey);
    if (sens != null) {
      final parsed = double.tryParse(sens);
      if (parsed != null) motionSensitivity = parsed;
    }
    _todayDate = DateTime.now();
    notifyListeners();
  }

  Future<void> addSteps(int amount) async {
    stepsToday += amount;
    await _save();
  }

  Future<void> resetToday() async {
    stepsToday = 0;
    await _save();
  }

  Future<void> _save() async {
    final key = _storageKeyPrefix + _todayKey();
    await AppStorage.setInt(key, stepsToday);
    notifyListeners();
  }

  double get progress => (stepsToday / dailyGoal).clamp(0.0, 1.0);

  Future<void> updateDailyGoal(int newGoal) async {
    if (newGoal <= 0) return;
    dailyGoal = newGoal;
    await AppStorage.setInt(_goalKey, dailyGoal);
    notifyListeners();
  }

  Future<void> _ensurePermissions() async {
    // Request only on Android devices
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await Permission.activityRecognition.request();
    }
  }

  void _listenToPedometer() {
    if (kIsWeb) {
      _listenToAccelerometer();
      return;
    }
    try {
      _stepStream = Pedometer.stepCountStream;
      _stepStream!.listen((event) {
        _onStep();
      }, onError: (_) {});
    } catch (_) {
      // If sensor not available, silently ignore; manual add still works.
      _listenToAccelerometer();
    }
  }

  void _listenToAccelerometer() {
    // Simple heuristic: count a step when the acceleration magnitude spikes above a threshold
    _accelSub?.cancel();
    double lastMag = 0;
    DateTime lastStep = DateTime.fromMillisecondsSinceEpoch(0);
    _accelSub = accelerometerEvents.listen((e) async {
      final mag = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
      final now = DateTime.now();
      if (!motionEnabled) {
        lastMag = mag;
        return;
      }
      final threshold = motionSensitivity;
      if (mag - lastMag > threshold && now.difference(lastStep).inMilliseconds > 350) {
        lastStep = now;
        await _onStep();
      }
      lastMag = mag;
    });
  }

  Future<void> setMotionEnabled(bool enabled) async {
    motionEnabled = enabled;
    await AppStorage.setInt(_motionEnabledKey, enabled ? 1 : 0);
    notifyListeners();
  }

  Future<void> setMotionSensitivity(double value) async {
    motionSensitivity = value;
    await AppStorage.setString(_motionSensitivityKey, value.toString());
    notifyListeners();
  }

  Future<void> _onStep() async {
    final now = DateTime.now();
    if (_todayDate == null || now.day != _todayDate!.day || now.month != _todayDate!.month || now.year != _todayDate!.year) {
      stepsToday = 0;
      _todayDate = now;
    }
    stepsToday += 1;
    await _save();
  }
}

class WaterModel extends ChangeNotifier {
  static const String _storageKeyPrefix = 'water_ml_';
  // milliliters consumed today
  int waterMlToday = 0;
  int dailyGoalMl = 2500;
  static const String _goalKey = 'water_goal_ml';

  Future<void> load() async {
    final key = _storageKeyPrefix + _todayKey();
    waterMlToday = await AppStorage.getInt(key) ?? 0;
    dailyGoalMl = await AppStorage.getInt(_goalKey) ?? dailyGoalMl;
    notifyListeners();
  }

  Future<void> addWater(int milliliters) async {
    waterMlToday += milliliters;
    await _save();
  }

  Future<void> resetToday() async {
    waterMlToday = 0;
    await _save();
  }

  Future<void> _save() async {
    final key = _storageKeyPrefix + _todayKey();
    await AppStorage.setInt(key, waterMlToday);
    notifyListeners();
  }

  double get progress => (waterMlToday / dailyGoalMl).clamp(0, 1);

  Future<void> updateDailyGoalMl(int newGoal) async {
    if (newGoal <= 0) return;
    dailyGoalMl = newGoal;
    await AppStorage.setInt(_goalKey, dailyGoalMl);
    notifyListeners();
  }
}

class ExerciseEntry {
  ExerciseEntry({required this.dateIso, required this.type, required this.durationMinutes});

  final String dateIso; // ISO 8601 string
  final String type;
  final int durationMinutes;

  Map<String, dynamic> toJson() => {
        'dateIso': dateIso,
        'type': type,
        'durationMinutes': durationMinutes,
      };

  static ExerciseEntry fromJson(Map<String, dynamic> map) => ExerciseEntry(
        dateIso: map['dateIso'] as String,
        type: map['type'] as String,
        durationMinutes: map['durationMinutes'] as int,
      );
}

class ExerciseModel extends ChangeNotifier {
  static const String _storageKey = 'exercise_entries';
  final List<ExerciseEntry> entries = <ExerciseEntry>[];

  Future<void> load() async {
    final raw = await AppStorage.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List<dynamic>;
      entries
        ..clear()
        ..addAll(list.map((e) => ExerciseEntry.fromJson(e as Map<String, dynamic>)));
    }
    notifyListeners();
  }

  Future<void> addEntry(String type, int durationMinutes) async {
    final now = DateTime.now();
    entries.insert(0, ExerciseEntry(dateIso: now.toIso8601String(), type: type, durationMinutes: durationMinutes));
    await _save();
  }

  Future<void> removeAt(int index) async {
    if (index < 0 || index >= entries.length) return;
    entries.removeAt(index);
    await _save();
  }

  Future<void> _save() async {
    final raw = jsonEncode(entries.map((e) => e.toJson()).toList());
    await AppStorage.setString(_storageKey, raw);
    notifyListeners();
  }
}

