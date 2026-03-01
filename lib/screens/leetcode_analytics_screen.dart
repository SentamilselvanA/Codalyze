import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/leetcode_provider.dart';
import '../models/leetcode_model.dart';
import '../utils/app_colors.dart';

class LeetCodeAnalyticsScreen extends StatelessWidget {
  const LeetCodeAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('LeetCode Analytics', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<LeetCodeProvider>(
        builder: (context, provider, child) {
          final heatmapData = _generateHeatmapData(provider.questions);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('Solve Heatmap'),
                const SizedBox(height: 15),
                _buildHeatmap(heatmapData),
                const SizedBox(height: 30),
                _buildSectionHeader('Difficulty Distribution'),
                const SizedBox(height: 15),
                _buildDifficultyPie(provider.difficultyDistribution),
                const SizedBox(height: 30),
                _buildSectionHeader('Top Topics'),
                const SizedBox(height: 15),
                _buildTopicList(provider.topicStats),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textMain),
    );
  }

  Widget _buildHeatmap(Map<DateTime, int> data) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.card),
      ),
      child: HeatMap(
        datasets: data,
        colorsets: {
          1: Colors.orange.withOpacity(0.2),
          2: Colors.orange.withOpacity(0.4),
          3: Colors.orange.withOpacity(0.6),
          5: Colors.orange.withOpacity(0.8),
          10: Colors.orange,
        },
        onClick: (value) {
          // Could show specific questions from that day
        },
        colorMode: ColorMode.opacity,
        showText: false,
        scrollable: true,
        textColor: AppColors.textMain,
      ),
    );
  }

  Widget _buildDifficultyPie(Map<LeetCodeDifficulty, int> distribution) {
    final total = distribution.values.fold(0, (sum, count) => sum + count);
    if (total == 0) return const Center(child: Text('No data', style: TextStyle(color: AppColors.textDim)));

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.card),
      ),
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(value: distribution[LeetCodeDifficulty.easy]!.toDouble(), color: Colors.green, title: 'Easy', radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
            PieChartSectionData(value: distribution[LeetCodeDifficulty.medium]!.toDouble(), color: Colors.orange, title: 'Med', radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
            PieChartSectionData(value: distribution[LeetCodeDifficulty.hard]!.toDouble(), color: Colors.red, title: 'Hard', radius: 50, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
          centerSpaceRadius: 40,
        ),
      ),
    );
  }

  Widget _buildTopicList(Map<String, int> topicStats) {
    final sortedTopics = topicStats.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    
    if (sortedTopics.isEmpty) return const Center(child: Text('No topics logged', style: TextStyle(color: AppColors.textDim)));

    return Column(
      children: sortedTopics.take(5).map((e) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.card),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(e.key, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
            Text('${e.value} Solved', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
          ],
        ),
      )).toList(),
    );
  }

  Map<DateTime, int> _generateHeatmapData(List<LeetCodeQuestion> questions) {
    Map<DateTime, int> data = {};
    for (var q in questions) {
      final date = DateTime(q.solvedAt.year, q.solvedAt.month, q.solvedAt.day);
      data[date] = (data[date] ?? 0) + 1;
    }
    return data;
  }
}
