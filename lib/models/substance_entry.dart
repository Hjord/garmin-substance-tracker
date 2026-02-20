import 'package:hive/hive.dart';

part 'substance_entry.g.dart';

@HiveType(typeId: 0)
class SubstanceEntry extends HiveObject {
  @HiveField(0)
  final int timestamp; // Unix timestamp in seconds

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final String? name;

  SubstanceEntry({
    required this.timestamp,
    required this.amount,
    this.name,
  });
}
