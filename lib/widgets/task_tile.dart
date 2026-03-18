import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter/services.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../utils/app_colors.dart';
import 'task_form.dart';
import '../providers/timer_provider.dart';
import '../screens/focus_timer_screen.dart';

class TaskTile extends StatelessWidget {
  final Task task;

  const TaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: task.isImportant ? AppColors.important.withOpacity(0.3) : AppColors.card,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Dismissible(
          key: Key(task.id),
          direction: DismissDirection.horizontal,
          background: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 20),
            color: AppColors.info,
            child: const Icon(Icons.snooze, color: Colors.white),
          ),
          secondaryBackground: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: AppColors.error,
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (direction) {
            if (direction == DismissDirection.endToStart) {
              context.read<TaskProvider>().softDeleteTask(task);
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Task moved to trash'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => context.read<TaskProvider>().restoreTask(task),
                  ),
                ),
              );
            } else {
              context.read<TaskProvider>().snoozeTask(task);
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Snoozed for 1 hour')),
              );
            }
          },
          child: InkWell(
            onTap: () => _showEditTaskSheet(context),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildStatusIndicator(context),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                task.title,
                                style: TextStyle(
                                  color: AppColors.textMain,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  decoration: task.status == TaskStatus.completed
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            if (task.isImportant)
                              const Icon(Icons.star, color: AppColors.important, size: 18),
                          ],
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            task.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textDim, fontSize: 13),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildTag(
                              _getCategoryName(task.category),
                              _getCategoryColor(task.category),
                            ),
                            const SizedBox(width: 8),
                            if (task.priority != TaskPriority.medium)
                              _buildTag(
                                task.priority.name.toUpperCase(),
                                _getPriorityColor(task.priority),
                              ),
                            const SizedBox(width: 8),
                            if (task.dueDate != null)
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today,
                                      size: 12, color: AppColors.textDim),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('MMM d').format(task.dueDate!),
                                    style: const TextStyle(
                                        color: AppColors.textDim, fontSize: 12),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildActionButtons(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (task.status == TaskStatus.completed) return const SizedBox.shrink();
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () {
            final updatedTask = task.copyWith(status: TaskStatus.completed, completedAt: DateTime.now());
            context.read<TaskProvider>().updateTask(updatedTask);
            HapticFeedback.mediumImpact();
          },
          icon: const Icon(Icons.check_circle_outline, color: AppColors.success, size: 28),
          tooltip: 'Mark Completed',
        ),
        IconButton(
          onPressed: () {
            context.read<TimerProvider>().startTimer(task);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FocusTimerScreen()),
            );
          },
          icon: const Icon(Icons.play_circle_outline, color: AppColors.primaryLight, size: 28),
          tooltip: 'Start Focus',
        ),
      ],
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return AppColors.success;
      case TaskPriority.medium:
        return AppColors.warning;
      case TaskPriority.high:
        return AppColors.error;
    }
  }

  Widget _buildStatusIndicator(BuildContext context) {
    IconData icon;
    Color color;

    switch (task.status) {
      case TaskStatus.completed:
        icon = Icons.check_circle;
        color = AppColors.success;
        break;
      case TaskStatus.inProgress:
        icon = Icons.radio_button_checked;
        color = AppColors.warning;
        break;
      case TaskStatus.pending:
      default:
        icon = Icons.radio_button_unchecked;
        color = AppColors.textDim;
        break;
    }

    return GestureDetector(
      onTap: () async {
        final newStatus = task.status == TaskStatus.completed
            ? TaskStatus.pending
            : (task.status == TaskStatus.pending ? TaskStatus.inProgress : TaskStatus.completed);
            
        final updatedTask = task.copyWith(
          status: newStatus,
          completedAt: newStatus == TaskStatus.completed ? DateTime.now() : null,  
        );
        
        if (newStatus == TaskStatus.completed) {
          if (await Vibration.hasVibrator() ?? false) {
            Vibration.vibrate(duration: 50);
          }
        }
        
        if (context.mounted) {
          context.read<TaskProvider>().updateTask(updatedTask);
        }
      },
      child: Icon(icon, color: color, size: 28),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _getCategoryName(TaskCategory category) {
    switch (category) {
      case TaskCategory.daily:
        return 'DAILY';
      case TaskCategory.monthly:
        return 'MONTHLY';
      case TaskCategory.yearly:
        return 'YEARLY';
      case TaskCategory.weekly:
        return 'WEEKLY';
    }
  }

  Color _getCategoryColor(TaskCategory category) {
    switch (category) {
      case TaskCategory.daily:
        return AppColors.accent2;
      case TaskCategory.monthly:
        return AppColors.primaryLight;
      case TaskCategory.yearly:
        return AppColors.accent1;
      case TaskCategory.weekly:
        return AppColors.info;
    }
  }

  void _showEditTaskSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskForm(task: task),
    );
  }
}
