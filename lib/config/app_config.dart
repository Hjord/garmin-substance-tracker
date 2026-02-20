enum SubstanceType { caffeine, alcohol }

class AppConfig {
  final String substanceName;
  final SubstanceType substanceType;
  final String unitLabel;
  final bool supportsConcentration;
  final String concentrationUnitLabel;
  final double defaultHalfLife;
  final double defaultEliminationRate;
  final double volumeOfDistribution;
  final double defaultWeight;
  final double defaultSleepThreshold;
  final double defaultOptimalThreshold;
  final double defaultMaxThreshold;

  AppConfig({
    required this.substanceName,
    required this.substanceType,
    required this.unitLabel,
    required this.supportsConcentration,
    required this.concentrationUnitLabel,
    required this.defaultHalfLife,
    required this.defaultEliminationRate,
    required this.volumeOfDistribution,
    required this.defaultWeight,
    required this.defaultSleepThreshold,
    required this.defaultOptimalThreshold,
    required this.defaultMaxThreshold,
  });

  static AppConfig caffeine() => AppConfig(
    substanceName: 'Caffeine',
    substanceType: SubstanceType.caffeine,
    unitLabel: 'mg',
    supportsConcentration: true,
    concentrationUnitLabel: 'mg/l',
    defaultHalfLife: 5.0,
    defaultEliminationRate: 0.0,
    volumeOfDistribution: 0.6,
    defaultWeight: 70.0,
    defaultSleepThreshold: 0.5,
    defaultOptimalThreshold: 200.0,
    defaultMaxThreshold: 400.0,
  );

  static AppConfig alcohol() => AppConfig(
    substanceName: 'Alcohol',
    substanceType: SubstanceType.alcohol,
    unitLabel: '‰',
    supportsConcentration: false,
    concentrationUnitLabel: '',
    defaultHalfLife: 5.0,
    defaultEliminationRate: 0.15,
    volumeOfDistribution: 0.6,
    defaultWeight: 70.0,
    defaultSleepThreshold: 0.5,
    defaultOptimalThreshold: 0.3,
    defaultMaxThreshold: 1.0,
  );
}
