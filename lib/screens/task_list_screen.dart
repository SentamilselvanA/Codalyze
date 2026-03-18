import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../utils/app_colors.dart';
import '../widgets/task_tile.dart';
import '../widgets/task_form.dart';
import '../services/backup_service.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Tasks'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              final provider = context.read<TaskProvider>();
              if (value == 'mark_all_daily') {
                provider.markAllDailyCompleted();
              } else if (value == 'clear_filters') {
                provider.clearFilters();
              } else if (value == 'export') {
                BackupService().exportTasksToPdf(provider.tasks);
              } else if (value == 'import') {
                _showImportDialog(context);
              }
            },
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'mark_all_daily',
                child: Row(
                  children: [
                    Icon(Icons.done_all, size: 18, color: AppColors.success),
                    SizedBox(width: 10),
                    Text('Mark All Daily Done'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_filters',
                child: Row(
                  children: [
                    Icon(Icons.filter_list_off, size: 18, color: AppColors.textDim),
                    SizedBox(width: 10),
                    Text('Clear Filters'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.ios_share, size: 18, color: AppColors.info),
                    SizedBox(width: 10),
                    Text('Export Data'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'import',
                child: Row(
                  children: [
                    Icon(Icons.file_download_outlined, size: 18, color: AppColors.accent2),
                    SizedBox(width: 10),
                    Text('Import Backup'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(context),
          _buildFilters(context),
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, provider, child) {
                final tasks = provider.tasks;

                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textDim),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks found',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 18),
                        ),
                      ],
                    ).animate().fadeIn(),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskTile(task: task)
                        .animate()
                        .fadeIn(delay: (index * 50).ms)
                        .slideX(begin: 0.1);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskSheet(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: TextField(
        onChanged: (val) => context.read<TaskProvider>().setSearchQuery(val),
        decoration: InputDecoration(
          hintText: 'Search tasks...',
          prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          hintStyle: const TextStyle(color: AppColors.textDim),
        ),
      ),
    ).animate().fadeIn().slideY(begin: -0.2);
  }

  Widget _buildFilters(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    isSelected: provider.filterCategory == null,
                    onTap: () => provider.setFilterCategory(null),
                  ),
                  _FilterChip(
                    label: 'Daily',
                    isSelected: provider.filterCategory == TaskCategory.daily,
                    onTap: () => provider.setFilterCategory(TaskCategory.daily),
                  ),
                   _FilterChip(
                    label: 'Weekly',
                    isSelected: provider.filterCategory == TaskCategory.weekly,
                    onTap: () => provider.setFilterCategory(TaskCategory.weekly),
                  ),
                  _FilterChip(
                    label: 'Monthly',
                    isSelected: provider.filterCategory == TaskCategory.monthly,
                    onTap: () => provider.setFilterCategory(TaskCategory.monthly),
                  ),
                  _FilterChip(
                    label: 'Yearly',
                    isSelected: provider.filterCategory == TaskCategory.yearly,
                    onTap: () => provider.setFilterCategory(TaskCategory.yearly),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Today',
                    isSelected: provider.filterToday,
                    onTap: () => provider.toggleFilterToday(),
                  ),
                  _FilterChip(
                    label: 'Completed',
                    isSelected: provider.filterStatus == TaskStatus.completed,
                    onTap: () => provider.setFilterStatus(
                      provider.filterStatus == TaskStatus.completed ? null : TaskStatus.completed,
                    ),
                  ),
                  _FilterChip(
                    label: 'Important',
                    isSelected: provider.filterImportant,
                    onTap: () => provider.toggleFilterImportant(),
                  ),
                  _FilterChip(
                    label: 'Pending',
                    isSelected: provider.filterStatus == TaskStatus.pending,
                    onTap: () => provider.setFilterStatus(
                      provider.filterStatus == TaskStatus.pending ? null : TaskStatus.pending,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ).animate().fadeIn(delay: 200.ms);
  }

  void _showImportDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Paste your backup JSON here:'),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: '[{"id": ...}]',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final tasks = await BackupService().importTasks(controller.text);
              if (tasks != null && context.mounted) {
                final provider = context.read<TaskProvider>();
                for (var task in tasks) {
                  await provider.addTask(task);
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Imported ${tasks.length} tasks')),
                );
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const TaskForm(),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryLight : AppColors.card,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
