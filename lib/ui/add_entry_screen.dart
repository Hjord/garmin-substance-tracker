import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_substance_tracker/config/app_config.dart';
import 'package:flutter_substance_tracker/main_common.dart';
import 'package:flutter_substance_tracker/providers/substance_provider.dart';
import 'package:flutter_substance_tracker/services/substance_math.dart';

class AddEntryScreen extends ConsumerWidget {
  const AddEntryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final tracker = ref.watch(substanceTrackerProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          children: [
            Text(
              'Add ${config.substanceName}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._getDrinkOptions(config).map((option) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[900],
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
                onPressed: () {
                  tracker.addEntry(option.amount, option.name);
                  Navigator.pop(context);
                },
                child: Column(
                  children: [
                    Text(option.name),
                    Text(
                      option.detail,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )),
            ElevatedButton(
              onPressed: () {
                tracker.undoLastEntry();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[900]),
              child: const Text('Undo Last'),
            ),
          ],
        ),
      ),
    );
  }

  List<DrinkOption> _getDrinkOptions(AppConfig config) {
    if (config.substanceType == SubstanceType.caffeine) {
      return [
        DrinkOption('Espresso', 64.0, '64 mg'),
        DrinkOption('Coffee', 95.0, '95 mg'),
        DrinkOption('Tea', 47.0, '47 mg'),
        DrinkOption('Soda', 40.0, '40 mg'),
        DrinkOption('Energy Drink', 150.0, '150 mg'),
      ];
    } else {
      return [
        DrinkOption('Beer', _calcAlcohol(33, 5, config), '33cl / 5%'),
        DrinkOption('Wine', _calcAlcohol(15, 12, config), '15cl / 12%'),
        DrinkOption('Shot', _calcAlcohol(4, 40, config), '4cl / 40%'),
      ];
    }
  }

  double _calcAlcohol(double cl, double abv, AppConfig config) {
    return SubstanceMath.calculateAlcoholAmount(
      cl: cl,
      abv: abv,
      weight: config.defaultWeight,
      r: 0.68, // DEFAULT_WIDMARK_R
      ethanolDensity: 0.789,
    );
  }
}

class DrinkOption {
  final String name;
  final double amount;
  final String detail;

  DrinkOption(this.name, this.amount, this.detail);
}
