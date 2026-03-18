import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
enum TaskCategory {
  @HiveField(0)
  daily,
  @HiveField(1)
  monthly,
  @HiveField(2)
  yearly,
  @HiveField(3)
  weekly,
}

@HiveType(typeId: 1)
enum TaskStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  completed,
}

@HiveType(typeId: 3)
enum TaskPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
}

@HiveType(typeId: 4)
enum RecurrenceType {
  @HiveField(0)
  none,
  @HiveField(1)
  daily,
  @HiveField(2)
  weekly,
  @HiveField(3)
  monthly,
}

@HiveType(typeId: 5)
class SubTask {
  @HiveField(0)
  final String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  bool isCompleted;

  SubTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });
}

@HiveType(typeId: 2)
class Task extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  TaskCategory category;

  @HiveField(4)
  TaskStatus status;

  @HiveField(5)
  bool isImportant;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  DateTime? dueDate;

  @HiveField(8)
  DateTime? completedAt;

  @HiveField(9)
  DateTime updatedAt;

  @HiveField(10)
  TaskPriority priority;

  @HiveField(11)
  List<SubTask> subTasks;

  @HiveField(12)
  RecurrenceType recurrence;

  @HiveField(13)
  List<String> tags;

  @HiveField(14)
  bool isArchived;

  @HiveField(15)
  DateTime? reminderTime;

  @HiveField(16)
  bool isDeleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    this.status = TaskStatus.pending,
    this.isImportant = false,
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
    this.completedAt,
    this.priority = TaskPriority.medium,
    this.subTasks = const [],
    this.recurrence = RecurrenceType.none,
    this.tags = const [],
    this.isArchived = false,
    this.reminderTime,
    this.isDeleted = false,
  });

  factory Task.create({
    required String title,
    String description = '',
    required TaskCategory category,
    bool isImportant = false,
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
    List<SubTask> subTasks = const [],
    RecurrenceType recurrence = RecurrenceType.none,
    List<String> tags = const [],
    DateTime? reminderTime,
  }) {
    final now = DateTime.now();
    return Task(
      id: const Uuid().v4(),
      title: title,
      description: description,
      category: category,
      isImportant: isImportant,
      createdAt: now,
      updatedAt: now,
      dueDate: dueDate,
      priority: priority,
      subTasks: subTasks,
      recurrence: recurrence,
      tags: tags,
      reminderTime: reminderTime,
    );
  }

  Task copyWith({
    String? title,
    String? description,
    TaskCategory? category,
    TaskStatus? status,
    bool? isImportant,
    DateTime? dueDate,
    DateTime? completedAt,
    DateTime? updatedAt,
    TaskPriority? priority,
    List<SubTask>? subTasks,
    RecurrenceType? recurrence,
    List<String>? tags,
    bool? isArchived,
    DateTime? reminderTime,
    bool? isDeleted,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      isImportant: isImportant ?? this.isImportant,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      priority: priority ?? this.priority,
      subTasks: subTasks ?? List.from(this.subTasks),
      recurrence: recurrence ?? this.recurrence,
      tags: tags ?? List.from(this.tags),
      isArchived: isArchived ?? this.isArchived,
      reminderTime: reminderTime ?? this.reminderTime,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  double get progress {
    if (subTasks.isEmpty) return status == TaskStatus.completed ? 1.0 : 0.0;
    final completedCount = subTasks.where((st) => st.isCompleted).length;
    return completedCount / subTasks.length;
  }
}
