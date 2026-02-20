import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_substance_tracker/main_common.dart';
import 'package:flutter_substance_tracker/models/substance_entry.dart';
import 'package:flutter_substance_tracker/models/substance_settings.dart';
import 'package:flutter_substance_tracker/services/substance_math.dart';

final entriesBoxProvider = Provider<Box<SubstanceEntry>>((ref) {
  return Hive.box<SubstanceEntry>('entries');
});

final settingsBoxProvider = Provider<Box<SubstanceSettings>>((ref) {
  return Hive.box<SubstanceSettings>('settings');
});

final entriesProvider = StreamProvider<List<SubstanceEntry>>((ref) {
  final box = ref.watch(entriesBoxProvider);
  return box.watch().map((_) => box.values.toList()..sort((a, b) => b.timestamp.compareTo(a.timestamp)));
});

final currentEntriesProvider = Provider<List<SubstanceEntry>>((ref) {
  final box = ref.watch(entriesBoxProvider);
  return box.values.toList()..sort((a, b) => b.timestamp.compareTo(a.timestamp));
});

final settingsProvider = StateNotifierProvider<SettingsNotifier, SubstanceSettings>((ref) {
  final box = ref.watch(settingsBoxProvider);
  final config = ref.watch(appConfigProvider);

  final initialSettings = box.get('current') ?? SubstanceSettings(
    halfLife: config.defaultHalfLife,
    eliminationRate: config.defaultEliminationRate,
    sleepThreshold: config.defaultSleepThreshold,
    optimalThreshold: config.defaultOptimalThreshold,
    maxThreshold: config.defaultMaxThreshold,
    showConcentration: config.supportsConcentration,
  );

  return SettingsNotifier(box, initialSettings);
});

class SettingsNotifier extends StateNotifier<SubstanceSettings> {
  final Box<SubstanceSettings> _box;

  SettingsNotifier(this._box, SubstanceSettings initialSettings) : super(initialSettings) {
    if (!_box.containsKey('current')) {
      _box.put('current', initialSettings);
    }
  }

  void updateSettings(SubstanceSettings settings) {
    state = settings;
    _box.put('current', settings);
  }
}

final substanceTrackerProvider = Provider<SubstanceTracker>((ref) {
  return SubstanceTracker(ref);
});

class SubstanceTracker {
  final Ref _ref;
  SubstanceTracker(this._ref);

  void addEntry(double amount, [String? name]) {
    final box = _ref.read(entriesBoxProvider);
    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    box.add(SubstanceEntry(timestamp: timestamp, amount: amount, name: name));
  }

  void undoLastEntry() {
    final box = _ref.read(entriesBoxProvider);
    if (box.isNotEmpty) {
      box.deleteAt(box.length - 1);
    }
  }

  void clearAllData() {
    final box = _ref.read(entriesBoxProvider);
    box.clear();
  }

  double getCurrentLevel() {
    final entries = _ref.read(currentEntriesProvider);
    final settings = _ref.read(settingsProvider);
    final config = _ref.read(appConfigProvider);

    return SubstanceMath.getLevelAtTime(
      targetTime: DateTime.now(),
      entries: entries,
      halfLife: settings.halfLife,
      eliminationRate: settings.eliminationRate,
      type: config.substanceType,
    );
  }
}
