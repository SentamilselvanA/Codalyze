// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leetcode_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LeetCodeQuestionAdapter extends TypeAdapter<LeetCodeQuestion> {
  @override
  final int typeId = 8;

  @override
  LeetCodeQuestion read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LeetCodeQuestion(
      id: fields[0] as String,
      title: fields[1] as String,
      link: fields[2] as String?,
      difficulty: fields[3] as LeetCodeDifficulty,
      tags: (fields[4] as List).cast<String>(),
      status: fields[5] as LeetCodeQuestionStatus,
      notes: fields[6] as String,
      timeTakenMinutes: fields[7] as int,
      attempts: fields[8] as int,
      solvedAt: fields[9] as DateTime,
      isBookmarked: fields[10] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LeetCodeQuestion obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.link)
      ..writeByte(3)
      ..write(obj.difficulty)
      ..writeByte(4)
      ..write(obj.tags)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.timeTakenMinutes)
      ..writeByte(8)
      ..write(obj.attempts)
      ..writeByte(9)
      ..write(obj.solvedAt)
      ..writeByte(10)
      ..write(obj.isBookmarked);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeetCodeQuestionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LeetCodeContestAdapter extends TypeAdapter<LeetCodeContest> {
  @override
  final int typeId = 9;

  @override
  LeetCodeContest read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LeetCodeContest(
      id: fields[0] as String,
      contestName: fields[1] as String,
      rank: fields[2] as int,
      ratingChange: fields[3] as double,
      date: fields[4] as DateTime,
      newRating: fields[5] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, LeetCodeContest obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.contestName)
      ..writeByte(2)
      ..write(obj.rank)
      ..writeByte(3)
      ..write(obj.ratingChange)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.newRating);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeetCodeContestAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LeetCodeProfileAdapter extends TypeAdapter<LeetCodeProfile> {
  @override
  final int typeId = 10;

  @override
  LeetCodeProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LeetCodeProfile(
      username: fields[0] as String,
      totalSolved: fields[1] as int,
      easySolved: fields[2] as int,
      mediumSolved: fields[3] as int,
      hardSolved: fields[4] as int,
      currentRating: fields[5] as double,
      peakRating: fields[6] as double,
      globalRanking: fields[7] as int,
      streak: fields[8] as int,
      activeDays: fields[10] as int,
      lastSyncAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, LeetCodeProfile obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.username)
      ..writeByte(1)
      ..write(obj.totalSolved)
      ..writeByte(2)
      ..write(obj.easySolved)
      ..writeByte(3)
      ..write(obj.mediumSolved)
      ..writeByte(4)
      ..write(obj.hardSolved)
      ..writeByte(5)
      ..write(obj.currentRating)
      ..writeByte(6)
      ..write(obj.peakRating)
      ..writeByte(7)
      ..write(obj.globalRanking)
      ..writeByte(8)
      ..write(obj.streak)
      ..writeByte(9)
      ..write(obj.lastSyncAt)
      ..writeByte(10)
      ..write(obj.activeDays);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeetCodeProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LeetCodeSnapshotAdapter extends TypeAdapter<LeetCodeSnapshot> {
  @override
  final int typeId = 11;

  @override
  LeetCodeSnapshot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LeetCodeSnapshot(
      date: fields[0] as DateTime,
      easySolved: fields[1] as int,
      mediumSolved: fields[2] as int,
      hardSolved: fields[3] as int,
      rating: fields[4] as double,
    );
  }

  @override
  void write(BinaryWriter writer, LeetCodeSnapshot obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.easySolved)
      ..writeByte(2)
      ..write(obj.mediumSolved)
      ..writeByte(3)
      ..write(obj.hardSolved)
      ..writeByte(4)
      ..write(obj.rating);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeetCodeSnapshotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LeetCodeDifficultyAdapter extends TypeAdapter<LeetCodeDifficulty> {
  @override
  final int typeId = 6;

  @override
  LeetCodeDifficulty read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return LeetCodeDifficulty.easy;
      case 1:
        return LeetCodeDifficulty.medium;
      case 2:
        return LeetCodeDifficulty.hard;
      default:
        return LeetCodeDifficulty.easy;
    }
  }

  @override
  void write(BinaryWriter writer, LeetCodeDifficulty obj) {
    switch (obj) {
      case LeetCodeDifficulty.easy:
        writer.writeByte(0);
        break;
      case LeetCodeDifficulty.medium:
        writer.writeByte(1);
        break;
      case LeetCodeDifficulty.hard:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeetCodeDifficultyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LeetCodeQuestionStatusAdapter
    extends TypeAdapter<LeetCodeQuestionStatus> {
  @override
  final int typeId = 7;

  @override
  LeetCodeQuestionStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return LeetCodeQuestionStatus.solved;
      case 1:
        return LeetCodeQuestionStatus.revisit;
      case 2:
        return LeetCodeQuestionStatus.attempted;
      default:
        return LeetCodeQuestionStatus.solved;
    }
  }

  @override
  void write(BinaryWriter writer, LeetCodeQuestionStatus obj) {
    switch (obj) {
      case LeetCodeQuestionStatus.solved:
        writer.writeByte(0);
        break;
      case LeetCodeQuestionStatus.revisit:
        writer.writeByte(1);
        break;
      case LeetCodeQuestionStatus.attempted:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeetCodeQuestionStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
