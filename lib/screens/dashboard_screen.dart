import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../utils/app_colors.dart';
import '../widgets/progress_card.dart';
import '../widgets/task_form.dart';
import 'task_list_screen.dart';
import 'analytics_screen.dart';
import '../providers/theme_provider.dart';
import '../providers/timer_provider.dart';
import 'focus_timer_screen.dart';
import '../providers/coding_profile_provider.dart';
import '../models/coding_profile_model.dart';
import 'coding_profile_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<TaskProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final categoryProgress = provider.categoryProgress;

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 100,
                  pinned: true,
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'Welcome Back',
                      style: TextStyle(
                        color: AppColors.textMain,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    centerTitle: false,
                    titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.analytics_outlined, color: AppColors.primaryLight),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                      ),
                    ),
                    Consumer<ThemeProvider>(
                      builder: (context, theme, child) {
                        return PopupMenuButton<ThemeModeCustom>(
                          icon: Icon(_getThemeIcon(theme.mode), color: AppColors.primaryLight),
                          onSelected: (mode) => theme.setMode(mode),
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: ThemeModeCustom.light, child: Text('Light Theme')),
                            const PopupMenuItem(value: ThemeModeCustom.dark, child: Text('Dark Theme')),
                            const PopupMenuItem(value: ThemeModeCustom.amoled, child: Text('AMOLED Black')),
                          ],
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildTimerCard(context),
                      _buildHeader(context, provider),
                      const SizedBox(height: 25),
                      _buildOverviewCard(context, provider),
                      const SizedBox(height: 30),
                      if (provider.totalTasks == 0)
                        _buildEmptyState(context),
                      if (provider.nextTask != null) ...[
                        _buildNextTaskCard(context, provider.nextTask!),
                        const SizedBox(height: 30),
                      ],
                      Text(
                        'Goal Progress',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMain,
                            ),
                      ).animate().fadeIn(delay: 200.ms).slideX(),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: ProgressCard(
                              title: 'Daily',
                              progress: _getProgress(provider, TaskCategory.daily),
                              color: AppColors.accent2,
                              icon: Icons.today,
                              completedCount: provider.detailedCategoryStats[TaskCategory.daily]?['completed'] ?? 0,
                              totalCount: provider.detailedCategoryStats[TaskCategory.daily]?['total'] ?? 0,
                              onTap: () => _navigateToTasks(context, provider, TaskCategory.daily),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: ProgressCard(
                              title: 'Monthly',
                              progress: _getProgress(provider, TaskCategory.monthly),
                              color: AppColors.primaryLight,
                              icon: Icons.calendar_month,
                              completedCount: provider.detailedCategoryStats[TaskCategory.monthly]?['completed'] ?? 0,
                              totalCount: provider.detailedCategoryStats[TaskCategory.monthly]?['total'] ?? 0,
                              onTap: () => _navigateToTasks(context, provider, TaskCategory.monthly),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 400.ms).scale(),
                      const SizedBox(height: 15),
                      ProgressCard(
                        title: 'Yearly Goals',
                        progress: _getProgress(provider, TaskCategory.yearly),
                        color: AppColors.accent1,
                        icon: Icons.auto_graph,
                        isWide: true,
                        completedCount: provider.detailedCategoryStats[TaskCategory.yearly]?['completed'] ?? 0,
                        totalCount: provider.detailedCategoryStats[TaskCategory.yearly]?['total'] ?? 0,
                        onTap: () => _navigateToTasks(context, provider, TaskCategory.yearly),
                      ).animate().fadeIn(delay: 600.ms).scale(),
                      const SizedBox(height: 25),
                      _buildCodingProfilesSummary(context),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () {
                          provider.clearFilters();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const TaskListScreen()),
                          );
                        },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.textMain,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: AppColors.card),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('View All Tasks'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                        ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2),
                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskSheet(context),
        backgroundColor: AppColors.primary,
        heroTag: 'dashboard_fab',
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ).animate().scale(delay: 1.seconds),
    );
  }

  Widget _buildTimerCard(BuildContext context) {
    return Consumer<TimerProvider>(
      builder: (context, timer, child) {
        if (!timer.isRunning) return const SizedBox.shrink();

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FocusTimerScreen()),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 60,
                      width: 60,
                      child: CircularProgressIndicator(
                        value: timer.progress,
                        color: Colors.white.withOpacity(0.3),
                        strokeWidth: 4,
                      ),
                    ),
                    Text(
                      timer.timerString,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timer.isPaused ? 'Paused' : 'Focusing on',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        timer.activeTask?.title ?? 'Task',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => timer.stopTimer(),
                  icon: const Icon(Icons.stop_circle, color: Colors.white, size: 32),
                ),
              ],
            ),
          ).animate().slideY(begin: -0.2).fadeIn(),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, TaskProvider provider) {
    if (provider.totalTasks == 0) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Today's Focus",
            style: TextStyle(
              color: AppColors.textMain,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: () {
              provider.clearFilters();
              provider.toggleFilterToday();
              Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskListScreen()));
            },
            child: const Text('View All', style: TextStyle(color: AppColors.primaryLight)),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, TaskProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppGradients.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Overall Completion',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(provider.completionRate * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.rocket_launch, color: Colors.white, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: provider.completionRate,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat(context, 'Done', provider.completedTasks, onTap: () {
                provider.clearFilters();
                provider.setFilterStatus(TaskStatus.completed);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskListScreen()));
              }),
              _buildStat(context, 'Pending', provider.pendingTasks, onTap: () {
                provider.clearFilters();
                provider.setFilterStatus(TaskStatus.pending);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskListScreen()));
              }),
              Tooltip(
                message: 'Streak increases when you complete at least 1 Daily task per day.',
                triggerMode: TooltipTriggerMode.tap,
                showDuration: const Duration(seconds: 3),
                child: _buildStat(context, 'Streak', provider.streak),
              ),
              _buildStat(context, 'Total', provider.totalTasks, onTap: () {
                provider.clearFilters();
                Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskListScreen()));
              }),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildStat(BuildContext context, String label, int count, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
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

  double _getProgress(TaskProvider provider, TaskCategory category) {
    final stats = provider.detailedCategoryStats[category];
    if (stats == null || stats['total'] == 0) return 0.0;
    return stats['completed']! / stats['total']!;
  }

  void _navigateToTasks(BuildContext context, TaskProvider provider, TaskCategory category) {
    provider.clearFilters();
    provider.setFilterCategory(category);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TaskListScreen()),
    );
  }

  Widget _buildDailyGoalCard(BuildContext context, TaskProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.card),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Daily Goal', style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('${provider.completedToday} / ${provider.dailyGoal} tasks completed', 
                    style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.edit_note, color: AppColors.primaryLight),
                onPressed: () => _showGoalDialog(context, provider),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: provider.dailyGoalProgress,
                  minHeight: 12,
                  backgroundColor: AppColors.card,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
                ),
              ),
              if (provider.dailyGoalProgress >= 1.0)
                const Positioned.fill(
                  child: Center(
                    child: Text('Goal Achieved! 🚀', 
                      style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1);
  }

  void _showGoalDialog(BuildContext context, TaskProvider provider) {
    int tempGoal = provider.dailyGoal;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Set Daily Goal', style: TextStyle(color: AppColors.textMain)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('How many tasks do you want to complete today?', 
                style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildGoalAdjustButton(Icons.remove, () {
                    if (tempGoal > 1) {
                      setDialogState(() => tempGoal--);
                    }
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Text(tempGoal.toString(), 
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primaryLight)),
                  ),
                  _buildGoalAdjustButton(Icons.add, () {
                    setDialogState(() => tempGoal++);
                  }),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text('Cancel', style: TextStyle(color: AppColors.textDim))
            ),
            ElevatedButton(
              onPressed: () {
                provider.setDailyGoal(tempGoal);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Save Goal', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalAdjustButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primaryLight),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Icon(Icons.rocket_launch_outlined, size: 80, color: AppColors.primary.withOpacity(0.5)),
          const SizedBox(height: 20),
          Text(
            'Ready to achieve your goals?',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textMain),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tap the Add Task button to get started.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
    );
  }

  Widget _buildNextTaskCard(BuildContext context, Task task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Focus",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textMain,
              ),
        ).animate().fadeIn(delay: 200.ms).slideX(),
        const SizedBox(height: 15),
        GestureDetector(
          onTap: () {
            // Can open TaskForm with this task
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => TaskForm(task: task),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: task.isImportant ? AppColors.important.withOpacity(0.5) : AppColors.card,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    final updatedTask = task.copyWith(status: TaskStatus.completed, completedAt: DateTime.now());
                    context.read<TaskProvider>().updateTask(updatedTask);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.success, width: 2),
                    ),
                    child: const Icon(Icons.check, color: AppColors.success, size: 28),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: const TextStyle(
                                color: AppColors.textMain,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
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
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms).scale(),
        ),
      ],
    );
  }

  Widget _buildCodingProfilesSummary(BuildContext context) {
    return Consumer<CodingProfileProvider>(
      builder: (context, provider, child) {
        final activeProfiles = provider.profiles.where((p) => p.isActive).toList();
        
        if (activeProfiles.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Coding Profiles',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMain,
                  ),
            ).animate().fadeIn(delay: 400.ms).slideX(),
            const SizedBox(height: 15),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeProfiles.length,
              separatorBuilder: (context, index) => const SizedBox(height: 15),
              itemBuilder: (context, index) {
                final profile = activeProfiles[index];
                final data = provider.profileData[profile.id];
                final hasError = profile.status == 'error' || (data != null && data['error'] != null);
                
                IconData iconData;
                switch (profile.platform) {
                  case CodingPlatform.leetcode: iconData = Icons.code; break;
                  case CodingPlatform.codeforces: iconData = Icons.assessment; break;
                  case CodingPlatform.codechef: iconData = Icons.restaurant_menu; break;
                  case CodingPlatform.skillrack: iconData = Icons.school; break;
                }

                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CodingProfileDetailScreen(profile: profile))),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: hasError ? Colors.redAccent.withOpacity(0.5) : AppColors.card),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                          child: Icon(iconData, color: Colors.orange, size: 28),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${profile.platform.name.toUpperCase()} - ${profile.username}', style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 16)),
                              if (hasError)
                                const Text('Sync Error. Tap to retry.', style: TextStyle(color: Colors.redAccent, fontSize: 12))
                              else if (data != null)
                                Text(
                                  '${data['primaryLabel']}: ${data['primaryValue']}',
                                  style: const TextStyle(color: AppColors.textDim, fontSize: 12),
                                )
                              else
                                const Text('Loading data...', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.textDim),
                      ],
                    ),
                  ).animate().fadeIn(delay: 500.ms).slideX(),
                );
              },
            ),
          ],
        );
      },
    );
  }

  IconData _getThemeIcon(ThemeModeCustom mode) {
    switch (mode) {
      case ThemeModeCustom.light:
        return Icons.light_mode;
      case ThemeModeCustom.amoled:
        return Icons.bedtime;
      case ThemeModeCustom.dark:
      default:
        return Icons.dark_mode;
    }
  }
}
