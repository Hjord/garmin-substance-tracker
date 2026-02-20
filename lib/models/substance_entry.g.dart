// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'substance_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SubstanceEntryAdapter extends TypeAdapter<SubstanceEntry> {
  @override
  final int typeId = 0;

  @override
  SubstanceEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubstanceEntry(
      timestamp: fields[0] as int,
      amount: fields[1] as double,
      name: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SubstanceEntry obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.timestamp)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.name);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubstanceEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
