import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/task_provider.dart';
import '../providers/coding_profile_provider.dart';
import '../models/coding_profile_model.dart';
import '../utils/app_colors.dart';
import '../providers/task_provider.dart';
import '../providers/coding_profile_provider.dart';
import '../models/coding_profile_model.dart';
import '../utils/app_colors.dart';
import 'coding_analytics_page.dart';
import 'coding_profile_detail_screen.dart';

class AnalyticsDashboardPage extends StatelessWidget {
  const AnalyticsDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => context.read<CodingProfileProvider>().refreshAllActive(),
        color: Colors.orange,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(title: 'Task Performance'),
              const SizedBox(height: 15),
              _buildTaskStats(context),
              const SizedBox(height: 30),
              _SectionHeader(
                title: 'Coding Profiles',
                action: TextButton(
                  onPressed: () {
                    // Navigate to Coding tab's compare or management? 
                    // User said: Clicking a card opens detailed platform view.
                    // For now, let's just show the cards.
                  },
                  child: const Text('Manage', style: TextStyle(color: Colors.orange)),
                ),
              ),
              const SizedBox(height: 15),
              _buildCodingStats(context),
              const SizedBox(height: 30),
              _buildCompareShortcut(context),
              const SizedBox(height: 100), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskStats(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
          childAspectRatio: 1.5,
          children: [
            _StatCard(title: 'Completion', value: '${(provider.completionRate * 100).toInt()}%', icon: Icons.donut_large, color: Colors.blue),
            _StatCard(title: 'Streak', value: '${provider.streak} Days', icon: Icons.local_fire_department, color: Colors.orange),
            _StatCard(title: 'Done', value: '${provider.completedTasks}', icon: Icons.check_circle_outline, color: Colors.green),
            _StatCard(title: 'Pending', value: '${provider.pendingTasks}', icon: Icons.pending_actions, color: Colors.redAccent),
          ],
        );
      },
    );
  }

  Widget _buildCodingStats(BuildContext context) {
    return Consumer<CodingProfileProvider>(
      builder: (context, provider, child) {
        final active = provider.activeProfiles;
        if (active.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text('No active profiles. Add them in Profile tab!', style: TextStyle(color: AppColors.textDim)),
            ),
          );
        }

        return Column(
          children: active.map((p) => _CodingProfileSummaryCard(profile: p)).toList(),
        );
      },
    );
  }

  Widget _buildCompareShortcut(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.orange.shade700, Colors.orange.shade400]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.compare_arrows, color: Colors.white, size: 40),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Compare Two Users', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                Text('Battle against friends on any platform', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
            onPressed: () {
              // Navigation to Compare tab
            },
          ),
        ],
      ),
    ).animate().shimmer(delay: 2.seconds);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? action;
  const _SectionHeader({required this.title, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
        if (action != null) action!,
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(color: AppColors.textMain, fontSize: 20, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }
}

class _CodingProfileSummaryCard extends StatelessWidget {
  final CodingProfile profile;
  const _CodingProfileSummaryCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CodingProfileProvider>();
    final data = provider.profileData[profile.id];
    final hasError = profile.status == 'error' || (data != null && data['error'] != null);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CodingProfileDetailScreen(profile: profile),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                _buildPlatformIcon(profile.platform),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.username, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
                      Text('${_getPlatformName(profile.platform)}${hasError ? " • Error syncing" : ""}', 
                        style: TextStyle(color: hasError ? Colors.redAccent : AppColors.textDim, fontSize: 12)),
                    ],
                  ),
                ),
                if (data != null && !hasError) 
                  Text('${data['primaryValue']} ${data['primaryLabel']}', 
                    style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12))
                else if (provider.isLoading)
                  const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  const Icon(Icons.sync_problem, color: Colors.redAccent, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformIcon(CodingPlatform platform) {
    IconData iconData;
    Color color;
    switch (platform) {
      case CodingPlatform.leetcode: iconData = Icons.code; color = Colors.orange; break;
      case CodingPlatform.codeforces: iconData = Icons.assessment; color = Colors.blue; break;
      case CodingPlatform.codechef: iconData = Icons.restaurant_menu; color = Colors.brown; break;
      case CodingPlatform.skillrack: iconData = Icons.school; color = Colors.green; break;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Icon(iconData, color: color, size: 24),
    );
  }

  String _getPlatformName(CodingPlatform platform) {
    switch (platform) {
      case CodingPlatform.leetcode: return 'LeetCode';
      case CodingPlatform.codeforces: return 'Codeforces';
      case CodingPlatform.codechef: return 'CodeChef';
      case CodingPlatform.skillrack: return 'SkillRack';
    }
  }
}
