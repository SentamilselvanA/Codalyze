// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'focus_area_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FocusAreaAdapter extends TypeAdapter<FocusArea> {
  @override
  final int typeId = 14;

  @override
  FocusArea read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FocusArea(
      id: fields[0] as String,
      name: fields[1] as String,
      status: fields[2] as FocusAreaStatus,
      notes: fields[3] as String,
      lastWorkedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, FocusArea obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.status)
      ..writeByte(3)
      ..write(obj.notes)
      ..writeByte(4)
      ..write(obj.lastWorkedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FocusAreaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FocusAreaStatusAdapter extends TypeAdapter<FocusAreaStatus> {
  @override
  final int typeId = 15;

  @override
  FocusAreaStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FocusAreaStatus.strong;
      case 1:
        return FocusAreaStatus.weak;
      default:
        return FocusAreaStatus.strong;
    }
  }

  @override
  void write(BinaryWriter writer, FocusAreaStatus obj) {
    switch (obj) {
      case FocusAreaStatus.strong:
        writer.writeByte(0);
        break;
      case FocusAreaStatus.weak:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FocusAreaStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
