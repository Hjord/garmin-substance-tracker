import 'dart:math';
import 'package:flutter_substance_tracker/config/app_config.dart';
import 'package:flutter_substance_tracker/models/substance_entry.dart';

class SubstanceMath {
  static double calculateRemaining({
    required double dosage,
    required double elapsedHours,
    required double halfLife,
    required double eliminationRate,
    required SubstanceType type,
  }) {
    if (elapsedHours < 0) return 0.0;

    if (type == SubstanceType.alcohol) {
      double remaining = dosage - (eliminationRate * elapsedHours);
      return remaining < 0.0 ? 0.0 : remaining;
    } else {
      if (halfLife <= 0) return 0.0;
      double decayFactor = pow(0.5, elapsedHours / halfLife) as double;
      return dosage * decayFactor;
    }
  }

  static double getLevelAtTime({
    required DateTime targetTime,
    required List<SubstanceEntry> entries,
    required double halfLife,
    required double eliminationRate,
    required SubstanceType type,
  }) {
    double total = 0.0;
    final targetTimestamp = targetTime.millisecondsSinceEpoch / 1000;

    for (var entry in entries) {
      if (entry.timestamp <= targetTimestamp) {
        double elapsedHours = (targetTimestamp - entry.timestamp) / 3600.0;
        total += calculateRemaining(
          dosage: entry.amount,
          elapsedHours: elapsedHours,
          halfLife: halfLife,
          eliminationRate: eliminationRate,
          type: type,
        );
      }
    }
    return total;
  }

  static double getConcentration({
    required double totalAmount,
    required double weight,
    required bool supportsConcentration,
    required double volumeOfDistribution,
  }) {
    if (!supportsConcentration) return 0.0;
    double vd = weight * volumeOfDistribution;
    if (vd <= 0) return 0.0;
    return totalAmount / vd;
  }

  static double calculateAlcoholAmount({
    required double cl,
    required double abv,
    required double weight,
    required double r,
    required double ethanolDensity,
  }) {
    double ml = cl * 10.0;
    double grams = ml * (abv / 100.0) * ethanolDensity;
    if (r <= 0 || weight <= 0) return 0.0;
    return grams / (r * weight);
  }
}
