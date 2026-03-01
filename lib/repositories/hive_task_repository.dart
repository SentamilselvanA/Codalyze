import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

class HiveTaskRepository {
  static const String _boxName = 'tasks_box';
  Box<Task>? _taskBox;

  Future<void> init() async {
    // Register Adapters if not already registered (usually done in main)
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskCategoryAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(TaskStatusAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(TaskAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(TaskPriorityAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(RecurrenceTypeAdapter());
    if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(SubTaskAdapter());

    _taskBox = await Hive.openBox<Task>(_boxName);
  }

  List<Task> getAllTasks() {
    return _taskBox?.values.toList() ?? [];
  }

  Future<void> addTask(Task task) async {
    await _taskBox?.put(task.id, task);
  }

  Future<void> updateTask(Task task) async {
    task.updatedAt = DateTime.now();
    await _taskBox?.put(task.id, task);
  }

  Future<void> deleteTask(Task task) async {
    await task.delete();
  }

  Future<void> clearAll() async {
    await _taskBox?.clear();
  }

  // Soft Delete
  Future<void> archiveTask(Task task) async {
    task.isArchived = true;
    task.updatedAt = DateTime.now();
    await task.save();
  }

  Future<void> unarchiveTask(Task task) async {
    task.isArchived = false;
    task.updatedAt = DateTime.now();
    await task.save();
  }

  Future<void> cleanupOldArchivedTasks() async {
    if (_taskBox == null) return;
    final now = DateTime.now();
    final tasksToDelete = _taskBox!.values.where((t) {
      if (!t.isArchived) return false;
      // Delete if archived more than 7 days ago
      return now.difference(t.updatedAt).inDays > 7;
    }).toList();

    for (var task in tasksToDelete) {
      await task.delete();
    }
  }
}
