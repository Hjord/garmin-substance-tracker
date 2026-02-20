// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'substance_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SubstanceSettingsAdapter extends TypeAdapter<SubstanceSettings> {
  @override
  final int typeId = 1;

  @override
  SubstanceSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubstanceSettings(
      halfLife: fields[0] as double,
      eliminationRate: fields[1] as double,
      sleepThreshold: fields[2] as double,
      optimalThreshold: fields[3] as double,
      maxThreshold: fields[4] as double,
      showConcentration: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, SubstanceSettings obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.halfLife)
      ..writeByte(1)
      ..write(obj.eliminationRate)
      ..writeByte(2)
      ..write(obj.sleepThreshold)
      ..writeByte(3)
      ..write(obj.optimalThreshold)
      ..writeByte(4)
      ..write(obj.maxThreshold)
      ..writeByte(5)
      ..write(obj.showConcentration);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubstanceSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
