import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/task_model.dart';
import '../repositories/hive_task_repository.dart';
import '../services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  final HiveTaskRepository _repository = HiveTaskRepository();
  bool _isInit = false;
  
  List<Task> _tasks = [];
  String _searchQuery = '';
  Timer? _debounceTimer;
  TaskCategory? _filterCategory;
  TaskStatus? _filterStatus;
  bool _filterImportant = false;
  bool _filterToday = false;
  bool _showArchived = false;
  int _dailyGoal = 5;

  int get dailyGoal => _dailyGoal;

  String get searchQuery => _searchQuery;
  TaskCategory? get filterCategory => _filterCategory;
  TaskStatus? get filterStatus => _filterStatus;
  bool get filterImportant => _filterImportant;
  bool get filterToday => _filterToday;
  bool get showArchived => _showArchived;

  List<Task> get tasks {
    return _tasks.where((task) {
      if (task.isDeleted) return false;
      if (task.isArchived != _showArchived) return false;

      final matchesSearch = task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _filterCategory == null || task.category == _filterCategory;
      final matchesStatus = _filterStatus == null || task.status == _filterStatus;
      final matchesImportant = !_filterImportant || task.isImportant;
      
      bool matchesToday = true;
      if (_filterToday) {
        if (task.dueDate == null) {
          matchesToday = false;
        } else {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final taskDate = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
          matchesToday = taskDate.isAtSameMomentAs(today);
        }
      }
      
      return matchesSearch && matchesCategory && matchesStatus && matchesImportant && matchesToday;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  bool get isLoading => !_isInit;

  Future<void> init() async {
    await _repository.init();
    await _repository.cleanupOldArchivedTasks();
    _isInit = true;
    _loadTasks();
  }

  void _loadTasks() {
    _tasks = _repository.getAllTasks();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    await _repository.addTask(task);
    if (task.dueDate != null) {
      await NotificationService().scheduleTaskReminder(task);
    }
    _loadTasks();
  }

  Future<void> deleteTask(Task task) async {
    await NotificationService().cancelTaskReminder(task);
    await _repository.deleteTask(task);
    _loadTasks();
  }

  Future<void> updateTask(Task task) async {
    // If task is being marked as completed and it's recurring, create next occurrence
    if (task.status == TaskStatus.completed && task.completedAt != null && task.recurrence != RecurrenceType.none) {
      _handleRecurrence(task);
    }

    await _repository.updateTask(task);
    if (task.dueDate != null) {
      await NotificationService().scheduleTaskReminder(task);
    } else {
      await NotificationService().cancelTaskReminder(task);
    }
    _loadTasks();
  }

  Future<void> archiveTask(Task task) async {
    await _repository.archiveTask(task);
    _loadTasks();
  }

  Future<void> unarchiveTask(Task task) async {
    await _repository.unarchiveTask(task);
    _loadTasks();
  }

  Future<void> softDeleteTask(Task task) async {
    final updated = task.copyWith(isDeleted: true, updatedAt: DateTime.now());
    await _repository.updateTask(updated);
    _loadTasks();
  }

  Future<void> restoreTask(Task task) async {
    final updated = task.copyWith(isDeleted: false, updatedAt: DateTime.now());
    await _repository.updateTask(updated);
    _loadTasks();
  }

  void toggleShowArchived() {
    _showArchived = !_showArchived;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = query;
      notifyListeners();
    });
  }

  void setFilterCategory(TaskCategory? category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setFilterStatus(TaskStatus? status) {
    _filterStatus = status;
    notifyListeners();
  }

  void toggleFilterImportant() {
    _filterImportant = !_filterImportant;
    notifyListeners();
  }

  void toggleFilterToday() {
    _filterToday = !_filterToday;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterCategory = null;
    _filterStatus = null;
    _filterImportant = false;
    _filterToday = false;
    notifyListeners();
  }

  // Quick Actions
  Future<void> markAllDailyCompleted() async {
    final dailyTasks = _tasks.where((t) => !t.isArchived && t.category == TaskCategory.daily && t.status != TaskStatus.completed).toList();
    for (var task in dailyTasks) {
      final updated = task.copyWith(status: TaskStatus.completed, completedAt: DateTime.now());
      await updateTask(updated);
    }
  }

  Future<void> snoozeTask(Task task) async {
    final newDueDate = (task.dueDate ?? DateTime.now()).add(const Duration(hours: 1));
    final updated = task.copyWith(dueDate: newDueDate);
    await updateTask(updated);
  }

  Future<void> moveToTomorrow(Task task) async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1, task.dueDate?.hour ?? 9, task.dueDate?.minute ?? 0);
    final updated = task.copyWith(dueDate: tomorrow);
    await updateTask(updated);
  }

  // Recurrance Logic
  void _handleRecurrence(Task task) {
    DateTime nextDate;
    switch (task.recurrence) {
      case RecurrenceType.daily:
        nextDate = task.createdAt.add(const Duration(days: 1));
        break;
      case RecurrenceType.weekly:
        nextDate = task.createdAt.add(const Duration(days: 7));
        break;
      case RecurrenceType.monthly:
        nextDate = DateTime(task.createdAt.year, task.createdAt.month + 1, task.createdAt.day);
        break;
      default:
        return;
    }

    // Check if a task for this recurrence already exists to avoid duplicates
    final alreadyExists = _tasks.any((t) => 
      t.title == task.title && 
      t.createdAt.year == nextDate.year && 
      t.createdAt.month == nextDate.month && 
      t.createdAt.day == nextDate.day
    );

    if (!alreadyExists) {
      final nextTask = Task.create(
        title: task.title,
        description: task.description,
        category: task.category,
        isImportant: task.isImportant,
        priority: task.priority,
        recurrence: task.recurrence,
        dueDate: task.dueDate != null ? nextDate.add(Duration(hours: task.dueDate!.hour, minutes: task.dueDate!.minute)) : null,
        subTasks: task.subTasks.map((s) => SubTask(id: DateTime.now().toString(), title: s.title)).toList(),
        tags: task.tags,
      );
      // We don't want to call addTask here because it would notifyListeners in a loop maybe? 
      // Actually addTask is async, so it's fine.
      addTask(nextTask);
    }
  }

  void setDailyGoal(int goal) {
    _dailyGoal = goal;
    notifyListeners();
  }

  // Analytics Helpers
  int get completedToday => _tasks.where((t) => 
    !t.isArchived && 
    !t.isDeleted && 
    t.status == TaskStatus.completed && 
    t.completedAt != null && 
    t.completedAt!.year == DateTime.now().year && 
    t.completedAt!.month == DateTime.now().month && 
    t.completedAt!.day == DateTime.now().day
  ).length;

  double get dailyGoalProgress => _dailyGoal == 0 ? 0 : (completedToday / _dailyGoal).clamp(0.0, 1.0);

  int get totalTasks => _tasks.where((t) => !t.isArchived && !t.isDeleted).length;
  int get completedTasks => _tasks.where((t) => !t.isArchived && !t.isDeleted && t.status == TaskStatus.completed).length;
  int get pendingTasks => _tasks.where((t) => !t.isArchived && !t.isDeleted && t.status == TaskStatus.pending).length;
  int get inProgressTasks => _tasks.where((t) => !t.isArchived && !t.isDeleted && t.status == TaskStatus.inProgress).length;

  String get averageCompletionTime {
    final completed = _tasks.where((t) => t.status == TaskStatus.completed && t.completedAt != null).toList();
    if (completed.isEmpty) return '0h';
    
    double totalHours = 0;
    for (var t in completed) {
      totalHours += t.completedAt!.difference(t.createdAt).inHours;
    }
    
    double avg = totalHours / completed.length;
    if (avg < 1) return '${(avg * 60).toInt()}m';
    if (avg > 24) return '${(avg / 24).toStringAsFixed(1)}d';
    return '${avg.toStringAsFixed(1)}h';
  }

  double get completionRate => totalTasks == 0 ? 0 : completedTasks / totalTasks;

  Map<TaskCategory, double> get categoryProgress {
    Map<TaskCategory, double> progress = {};
    for (var cat in TaskCategory.values) {
      final catTasks = _tasks.where((t) => !t.isArchived && t.category == cat).toList();
      if (catTasks.isEmpty) {
        progress[cat] = 0;
      } else {
        final completed = catTasks.where((t) => t.status == TaskStatus.completed).length;
        progress[cat] = completed / catTasks.length;
      }
    }
    return progress;
  }

  Map<TaskCategory, Map<String, int>> get detailedCategoryStats {
    Map<TaskCategory, Map<String, int>> stats = {};
    for (var cat in TaskCategory.values) {
      final catTasks = _tasks.where((t) => !t.isArchived && !t.isDeleted && t.category == cat).toList();
      final completed = catTasks.where((t) => t.status == TaskStatus.completed).length;
      stats[cat] = {
        'total': catTasks.length,
        'completed': completed,
      };
    }
    return stats;
  }

  // Heatmap: Map of Date (without time) to count of completed tasks
  Map<DateTime, int> get completionHeatmap {
    Map<DateTime, int> heatmap = {};
    final completedTasks = _tasks.where((t) => t.status == TaskStatus.completed && t.completedAt != null);
    for (var t in completedTasks) {
      final date = DateTime(t.completedAt!.year, t.completedAt!.month, t.completedAt!.day);
      heatmap[date] = (heatmap[date] ?? 0) + 1;
    }
    return heatmap;
  }

  // Trend: completion % over last 7 days
  List<FlSpot> get completionTrend {
    List<FlSpot> spots = [];
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayTasks = _tasks.where((t) => 
        !t.isArchived && !t.isDeleted &&
        t.createdAt.isBefore(date.add(const Duration(days: 1))) &&
        (t.status != TaskStatus.completed || t.completedAt == null || t.completedAt!.isBefore(date.add(const Duration(days: 1))))
      ).toList();
      
      final dayCompleted = dayTasks.where((t) => t.status == TaskStatus.completed && t.completedAt != null && t.completedAt!.day == date.day).length;
      final dayTotal = dayTasks.length;
      
      double percentage = dayTotal == 0 ? 0 : (dayCompleted / dayTotal) * 100;
      spots.add(FlSpot((6 - i).toDouble(), percentage));
    }
    return spots;
  }

  // Next Task (Highest priority, uncompleted, mostly daily, important)
  Task? get nextTask {
    final pendingTasks = _tasks.where((t) => !t.isArchived && !t.isDeleted && t.status != TaskStatus.completed).toList();
    if (pendingTasks.isEmpty) return null;

    // Sort by Important > Due Date (closest) > Priority > Created At
    pendingTasks.sort((a, b) {
      if (a.isImportant && !b.isImportant) return -1;
      if (!a.isImportant && b.isImportant) return 1;

      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      }
      if (a.dueDate != null && b.dueDate == null) return -1;
      if (a.dueDate == null && b.dueDate != null) return 1;

      // Priority enum: 0=low, 1=medium, 2=high.  We want high first.
      if (a.priority.index > b.priority.index) return -1;
      if (a.priority.index < b.priority.index) return 1;

      return a.createdAt.compareTo(b.createdAt);
    });

    return pendingTasks.first;
  }

  // Streak Logic
  int get streak {
    if (_tasks.isEmpty) return 0;
    
    // Get all unique dates where tasks were completed
    final completedDates = _tasks
        .where((t) => t.status == TaskStatus.completed)
        .map((t) => DateTime(t.createdAt.year, t.createdAt.month, t.createdAt.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    if (completedDates.isEmpty) return 0;

    int currentStreak = 0;
    DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    // Check if user completed something today or yesterday
    if (completedDates.first.isBefore(today.subtract(const Duration(days: 1)))) {
      return 0; // Streak broken
    }

    DateTime checkDate = completedDates.first;
    currentStreak = 1;

    for (int i = 1; i < completedDates.length; i++) {
      if (completedDates[i].isAtSameMomentAs(checkDate.subtract(const Duration(days: 1)))) {
        currentStreak++;
        checkDate = completedDates[i];
      } else {
        break;
      }
    }

    return currentStreak;
  }

  String generateInsightText() {
    final daily = detailedCategoryStats[TaskCategory.daily]?['completed'] ?? 0;
    final dailyTotal = detailedCategoryStats[TaskCategory.daily]?['total'] ?? 0;
    final monthly = detailedCategoryStats[TaskCategory.monthly]?['completed'] ?? 0;
    final monthlyTotal = detailedCategoryStats[TaskCategory.monthly]?['total'] ?? 0;
    
    double dRate = dailyTotal == 0 ? 0 : daily / dailyTotal;
    double mRate = monthlyTotal == 0 ? 0 : monthly / monthlyTotal;
    
    if (dRate > mRate && (dRate - mRate) > 0.1) {
      return "You focus more on Daily tasks than Monthly goals. Great consistency!";
    } else if (mRate > dRate && (mRate - dRate) > 0.1) {
      return "You hit your Monthly milestones effectively. Don't forget daily habits!";
    } else if (dailyTotal == 0 && monthlyTotal == 0) {
      return "Start adding tasks to see personalized insights.";
    } else {
      return "You have a balanced approach across goal categories.";
    }
  }
}
