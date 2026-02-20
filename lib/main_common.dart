import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_substance_tracker/config/app_config.dart';
import 'package:flutter_substance_tracker/models/substance_entry.dart';
import 'package:flutter_substance_tracker/models/substance_settings.dart';
import 'package:flutter_substance_tracker/ui/main_tracker_screen.dart';
import 'package:flutter_substance_tracker/services/native_service.dart';
import 'package:flutter_substance_tracker/providers/substance_provider.dart';

Future<void> mainCommon(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(SubstanceEntryAdapter());
  Hive.registerAdapter(SubstanceSettingsAdapter());

  await Hive.openBox<SubstanceEntry>('entries');
  await Hive.openBox<SubstanceSettings>('settings');

  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(config),
    ],
  );

  // Initial update and listen for changes
  _setupNativeUpdates(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SubstanceTrackerApp(),
    ),
  );
}

void _setupNativeUpdates(ProviderContainer container) {
  container.listen(entriesProvider, (previous, next) {
    _performNativeUpdate(container);
  });
  _performNativeUpdate(container); // Initial
}

void _performNativeUpdate(ProviderContainer container) {
  final config = container.read(appConfigProvider);
  final entries = container.read(currentEntriesProvider);
  final settings = container.read(settingsProvider);

  final logsJson = jsonEncode(entries.map((e) => {
    'timestamp': e.timestamp,
    'amount': e.amount,
  }).toList());

  NativeService.updateNativeData(
    label: config.unitLabel,
    substanceName: config.substanceName,
    decayMode: config.substanceType == SubstanceType.caffeine ? "EXPONENTIAL" : "LINEAR",
    halfLife: settings.halfLife,
    eliminationRate: settings.eliminationRate,
    logsJson: logsJson,
  );
}

final appConfigProvider = Provider<AppConfig>((ref) => throw UnimplementedError());

class SubstanceTrackerApp extends StatelessWidget {
  const SubstanceTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Substance Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.orange,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MainTrackerScreen(),
    );
  }
}
