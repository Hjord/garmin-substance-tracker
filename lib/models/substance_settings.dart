import 'package:hive/hive.dart';

part 'substance_settings.g.dart';

@HiveType(typeId: 1)
class SubstanceSettings extends HiveObject {
  @HiveField(0)
  final double halfLife;

  @HiveField(1)
  final double eliminationRate;

  @HiveField(2)
  final double sleepThreshold;

  @HiveField(3)
  final double optimalThreshold;

  @HiveField(4)
  final double maxThreshold;

  @HiveField(5)
  final bool showConcentration;

  SubstanceSettings({
    required this.halfLife,
    required this.eliminationRate,
    required this.sleepThreshold,
    required this.optimalThreshold,
    required this.maxThreshold,
    required this.showConcentration,
  });

  SubstanceSettings copyWith({
    double? halfLife,
    double? eliminationRate,
    double? sleepThreshold,
    double? optimalThreshold,
    double? maxThreshold,
    bool? showConcentration,
  }) {
    return SubstanceSettings(
      halfLife: halfLife ?? this.halfLife,
      eliminationRate: eliminationRate ?? this.eliminationRate,
      sleepThreshold: sleepThreshold ?? this.sleepThreshold,
      optimalThreshold: optimalThreshold ?? this.optimalThreshold,
      maxThreshold: maxThreshold ?? this.maxThreshold,
      showConcentration: showConcentration ?? this.showConcentration,
    );
  }
}
