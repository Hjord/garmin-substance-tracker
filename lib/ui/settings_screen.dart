import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_substance_tracker/config/app_config.dart';
import 'package:flutter_substance_tracker/main_common.dart';
import 'package:flutter_substance_tracker/providers/substance_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final config = ref.watch(appConfigProvider);
    final tracker = ref.watch(substanceTrackerProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          children: [
            const Text(
              'Settings',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Show Concentration', style: TextStyle(fontSize: 12)),
              value: settings.showConcentration,
              onChanged: (val) {
                ref.read(settingsProvider.notifier).updateSettings(
                  settings.copyWith(showConcentration: val),
                );
              },
            ),
            ListTile(
              dense: true,
              title: const Text('Metabolism'),
              subtitle: Text(
                config.substanceType == SubstanceType.caffeine
                    ? 'Half-life: ${settings.halfLife}h'
                    : 'Rate: ${settings.eliminationRate}‰/h',
                style: const TextStyle(fontSize: 10),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                tracker.clearAllData();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[900]),
              child: const Text('Clear All Data'),
            ),
          ],
        ),
      ),
    );
  }
}
