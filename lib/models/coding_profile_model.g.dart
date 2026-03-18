// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coding_profile_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CodingProfileAdapter extends TypeAdapter<CodingProfile> {
  @override
  final int typeId = 13;

  @override
  CodingProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CodingProfile(
      id: fields[0] as String,
      platform: fields[1] as CodingPlatform,
      username: fields[2] as String,
      isActive: fields[3] as bool,
      addedAt: fields[4] as DateTime,
      lastSyncAt: fields[5] as DateTime?,
      status: fields[6] as String,
      cachedStatsJson: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CodingProfile obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.platform)
      ..writeByte(2)
      ..write(obj.username)
      ..writeByte(3)
      ..write(obj.isActive)
      ..writeByte(4)
      ..write(obj.addedAt)
      ..writeByte(5)
      ..write(obj.lastSyncAt)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.cachedStatsJson);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CodingProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CodingPlatformAdapter extends TypeAdapter<CodingPlatform> {
  @override
  final int typeId = 12;

  @override
  CodingPlatform read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CodingPlatform.leetcode;
      case 1:
        return CodingPlatform.codechef;
      case 2:
        return CodingPlatform.codeforces;
      case 3:
        return CodingPlatform.skillrack;
      default:
        return CodingPlatform.leetcode;
    }
  }

  @override
  void write(BinaryWriter writer, CodingPlatform obj) {
    switch (obj) {
      case CodingPlatform.leetcode:
        writer.writeByte(0);
        break;
      case CodingPlatform.codechef:
        writer.writeByte(1);
        break;
      case CodingPlatform.codeforces:
        writer.writeByte(2);
        break;
      case CodingPlatform.skillrack:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CodingPlatformAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
