import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/leetcode_provider.dart';
import '../models/leetcode_model.dart';
import '../utils/app_colors.dart';
import 'leetcode_question_log_screen.dart';
import 'leetcode_contest_screen.dart';
import 'leetcode_analytics_screen.dart';

class LeetCodeDashboardScreen extends StatelessWidget {
  const LeetCodeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<LeetCodeProvider>(
        builder: (context, provider, child) {
          if (provider.profile == null || provider.profile!.username.isEmpty) {
            return _buildConnectState(context, provider);
          }

          return CustomScrollView(
            slivers: [
              _buildAppBar(context, provider),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildStatsGrid(provider),
                    const SizedBox(height: 25),
                    _buildRatingCard(context, provider),
                    const SizedBox(height: 25),
                    _buildDailyGoalCard(provider),
                    const SizedBox(height: 30),
                    _buildQuickActions(context),
                    const SizedBox(height: 30),
                    _buildSectionHeader('Strong & Focus Areas'),
                    const SizedBox(height: 15),
                    _buildFocusAreas(context, provider),
                    const SizedBox(height: 30),
                    _buildSectionHeader('Achievements'),
                    const SizedBox(height: 15),
                    _buildAchievements(provider),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LeetCodeQuestionLogScreen()),
        ),
        heroTag: 'leetcode_fab',
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.add),
        label: const Text('Log Question'),
      ).animate().scale(delay: 1.seconds),
    );
  }

  Widget _buildConnectState(BuildContext context, LeetCodeProvider provider) {
    final controller = TextEditingController();
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.code, size: 80, color: Colors.orange),
              const SizedBox(height: 20),
              const Text(
                'Connect LeetCode',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain),
              ),
              const SizedBox(height: 10),
              const Text(
                'Enter your username to sync your solve stats and contest rating.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: controller,
                style: const TextStyle(color: AppColors.textMain),
                decoration: InputDecoration(
                  hintText: 'LeetCode Username',
                  hintStyle: const TextStyle(color: AppColors.textDim),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  prefixIcon: const Icon(Icons.person, color: Colors.orange),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: provider.isLoading ? null : () => provider.syncProfile(controller.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: provider.isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Sync Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () => _showManualEntryDialog(context, provider),
                child: const Text('Setup Manually', style: TextStyle(color: Colors.orange)),
              ),
              if (provider.error != null) ...[
                 const SizedBox(height: 20),
                 Text(provider.error!, style: const TextStyle(color: AppColors.error), textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  void _showManualEntryDialog(BuildContext context, LeetCodeProvider provider) {
    final userController = TextEditingController();
    final easyController = TextEditingController(text: '0');
    final medController = TextEditingController(text: '0');
    final hardController = TextEditingController(text: '0');
    final rankController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Manual Stats Entry', style: TextStyle(color: AppColors.textMain)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildManualField('Username', userController),
              _buildManualField('Easy Solved', easyController, isNumber: true),
              _buildManualField('Medium Solved', medController, isNumber: true),
              _buildManualField('Hard Solved', hardController, isNumber: true),
              _buildManualField('Global Rank', rankController, isNumber: true),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final profile = LeetCodeProfile(
                username: userController.text,
                totalSolved: int.parse(easyController.text) + int.parse(medController.text) + int.parse(hardController.text),
                easySolved: int.parse(easyController.text),
                mediumSolved: int.parse(medController.text),
                hardSolved: int.parse(hardController.text),
                currentRating: 0,
                globalRanking: int.tryParse(rankController.text) ?? 0,
                lastSyncAt: DateTime.now(),
              );
              provider.saveManualProfile(profile);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Save Stats'),
          ),
        ],
      ),
    );
  }

  Widget _buildManualField(String label, TextEditingController controller, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: AppColors.textMain),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.textDim),
          enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.card)),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, LeetCodeProvider provider) {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppColors.background,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          provider.profile?.username ?? 'LeetCode',
          style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.picture_as_pdf, color: Colors.orange),
          onPressed: () => provider.exportToPdf(),
          tooltip: 'Export PDF Report',
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.orange),
          onPressed: () => provider.syncProfile(provider.profile!.username),
        ),
        IconButton(
          icon: const Icon(Icons.logout, color: AppColors.textDim),
          onPressed: () => provider.logout(),
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildStatsGrid(LeetCodeProvider provider) {
    final profile = provider.profile!;
    return Row(
      children: [
        _buildStatRing('Easy', profile.easySolved, Colors.green),
        const SizedBox(width: 15),
        _buildStatRing('Medium', profile.mediumSolved, Colors.orange),
        const SizedBox(width: 15),
        _buildStatRing('Hard', profile.hardSolved, Colors.red),
      ],
    ).animate().fadeIn().slideX();
  }

  Widget _buildStatRing(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.card),
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 60,
                  width: 60,
                  child: CircularProgressIndicator(
                    value: 1.0, // This should be vs a goal or total
                    strokeWidth: 4,
                    backgroundColor: color.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                Text('$count', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMain)),
              ],
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingCard(BuildContext context, LeetCodeProvider provider) {
    final profile = provider.profile!;
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeetCodeContestScreen())),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFA000), Color(0xFFFF6F00)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Contest Rating', style: TextStyle(color: Colors.white70, fontSize: 14)),
                Icon(Icons.trending_up, color: Colors.white, size: 28),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              profile.currentRating.toInt().toString(),
              style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSmallStat('Ranking', '#${profile.globalRanking}'),
                _buildSmallStat('Streak', '${profile.streak} Days'),
                _buildSmallStat('Last Sync', 'Just now'),
              ],
            ),
          ],
        ),
      ),
    ).animate().scale(delay: 200.ms);
  }

  Widget _buildSmallStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget _buildDailyGoalCard(LeetCodeProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.card),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Daily Practice', style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('Target: 3 problems per day', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                ],
              ),
              Icon(Icons.auto_awesome, color: Colors.orange.withOpacity(0.5)),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (provider.solvedToday / 3).clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: AppColors.card,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
            ),
          ),
          const SizedBox(height: 10),
          Text('${provider.solvedToday} / 3 Solved', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        _buildActionTile(context, 'Analytics', Icons.analytics_outlined, Colors.blue),
        const SizedBox(width: 15),
        _buildActionTile(context, 'Contests', Icons.leaderboard_outlined, Colors.purple),
      ],
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildActionTile(BuildContext context, String label, IconData icon, Color color) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (label == 'Analytics') {
             Navigator.push(context, MaterialPageRoute(builder: (_) => LeetCodeAnalyticsScreen()));
          } else if (label == 'Contests') {
             Navigator.push(context, MaterialPageRoute(builder: (_) => LeetCodeContestScreen()));
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.card),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain),
    ).animate().fadeIn().slideX();
  }

  Widget _buildAchievements(LeetCodeProvider provider) {
    // ... (rest of the code shifted down or kept here)
    final achievements = provider.achievements;
    if (achievements.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.card),
        ),
        child: const Center(
          child: Text('Solve more problems to earn badges!', style: TextStyle(color: AppColors.textDim)),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 2.5,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final badge = achievements[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.orange.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Text(badge['icon'], style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(badge['title'], style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(badge['desc'], style: const TextStyle(color: AppColors.textDim, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFocusAreas(BuildContext context, LeetCodeProvider provider) {
    final strongAreas = provider.focusAreas.where((a) => a.status == FocusAreaStatus.strong).toList();
    final weakAreas = provider.focusAreas.where((a) => a.status == FocusAreaStatus.weak).toList();
    final suggested = provider.suggestedStrongAreas;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (strongAreas.isNotEmpty || suggested.isNotEmpty) ...[
          const Text('Strong Areas', style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...strongAreas.map((a) => _buildAreaChip(context, a, provider, true)),
              ...suggested.map((s) => _buildSuggestedChip(context, s, provider)),
            ],
          ),
          const SizedBox(height: 20),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Weak Areas / Need Focus', style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: () => _showAddFocusAreaDialog(context, provider),
              icon: const Icon(Icons.add, size: 16, color: Colors.orange),
              label: const Text('Add', style: TextStyle(color: Colors.orange, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (weakAreas.isEmpty)
          const Text('No focus areas added yet. Manually add topics you want to improve!', style: TextStyle(color: AppColors.textDim, fontSize: 12))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: weakAreas.map((a) => _buildAreaChip(context, a, provider, false)).toList(),
          ),
      ],
    );
  }

  Widget _buildAreaChip(BuildContext context, FocusArea area, LeetCodeProvider provider, bool isStrong) {
    return GestureDetector(
      onLongPress: () => provider.deleteFocusArea(area.id),
      onTap: () => provider.toggleFocusAreaStatus(area),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isStrong ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isStrong ? Colors.green.withOpacity(0.5) : Colors.red.withOpacity(0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isStrong ? Icons.check_circle : Icons.error_outline, size: 14, color: isStrong ? Colors.green : Colors.red),
            const SizedBox(width: 6),
            Text(area.name, style: TextStyle(color: isStrong ? Colors.green : Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestedChip(BuildContext context, String topic, LeetCodeProvider provider) {
    return GestureDetector(
      onTap: () {
        provider.addFocusArea(FocusArea.create(name: topic, status: FocusAreaStatus.strong));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.withOpacity(0.3), style: BorderStyle.solid),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bolt, size: 14, color: Colors.blue),
            const SizedBox(width: 6),
            Text(topic, style: const TextStyle(color: Colors.blue, fontSize: 12)),
            const SizedBox(width: 4),
            const Icon(Icons.add, size: 12, color: Colors.blue),
          ],
        ),
      ),
    );
  }

  void _showAddFocusAreaDialog(BuildContext context, LeetCodeProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Add Area to Focus', style: TextStyle(color: AppColors.textMain)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textMain),
          decoration: const InputDecoration(
            hintText: 'e.g., Dynamic Programming, Graphs',
            hintStyle: TextStyle(color: AppColors.textDim),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                provider.addFocusArea(FocusArea.create(name: controller.text, status: FocusAreaStatus.weak));
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
