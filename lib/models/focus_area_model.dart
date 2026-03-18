import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'focus_area_model.g.dart';

@HiveType(typeId: 15)
enum FocusAreaStatus {
  @HiveField(0)
  strong,
  @HiveField(1)
  weak,
}

@HiveType(typeId: 14)
class FocusArea extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  FocusAreaStatus status;

  @HiveField(3)
  String notes;

  @HiveField(4)
  DateTime lastWorkedAt;

  FocusArea({
    required this.id,
    required this.name,
    this.status = FocusAreaStatus.weak,
    this.notes = '',
    required this.lastWorkedAt,
  });

  factory FocusArea.create({
    required String name,
    FocusAreaStatus status = FocusAreaStatus.weak,
    String notes = '',
  }) {
    return FocusArea(
      id: const Uuid().v4(),
      name: name,
      status: status,
      notes: notes,
      lastWorkedAt: DateTime.now(),
    );
  }

  FocusArea copyWith({
    String? name,
    FocusAreaStatus? status,
    String? notes,
    DateTime? lastWorkedAt,
  }) {
    return FocusArea(
      id: id,
      name: name ?? this.name,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      lastWorkedAt: lastWorkedAt ?? this.lastWorkedAt,
    );
  }
}
