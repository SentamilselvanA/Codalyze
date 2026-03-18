import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../utils/app_colors.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Analytics'),
        backgroundColor: Colors.transparent,
        actions: [
          Consumer<TaskProvider>(
            builder: (context, provider, child) => IconButton(
              icon: const Icon(Icons.picture_as_pdf, color: Colors.orange),
              tooltip: 'Export PDF',
              onPressed: provider.totalTasks > 0 ? () => _exportToPdf(context, provider) : null,
            ),
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, child) {
          if (provider.totalTasks == 0) {
            return const Center(child: Text('Add tasks to see analytics', style: TextStyle(color: AppColors.textDim)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummarySection(provider),
                const SizedBox(height: 30),
                _buildInsightText(provider),
                const SizedBox(height: 30),
                _buildChartContainer(
                  title: '7-Day Completion Trend',
                  chart: _buildTrendLineChart(provider),
                ),
                const SizedBox(height: 30),
                _buildHeatmapContainer(context, provider),
                const SizedBox(height: 30),
                _buildChartContainer(
                  title: 'Task Status Distribution',
                  chart: _buildPieChart(provider),
                ),
                const SizedBox(height: 30),
                _buildChartContainer(
                  title: 'Completion by Category',
                  chart: _buildBarChart(provider),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _exportToPdf(BuildContext context, TaskProvider provider) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Personal Task Tracker Analytics',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Generated on: ${DateTime.now().toLocal().toString().split('.')[0]}',
                  style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey)),
              pw.SizedBox(height: 30),
              pw.Header(level: 1, text: 'Summary'),
              pw.Text('Total Tasks: ${provider.totalTasks}', style: const pw.TextStyle(fontSize: 16)),
              pw.SizedBox(height: 5),
              pw.Text('Completed Tasks: ${provider.completedTasks}', style: const pw.TextStyle(fontSize: 16)),
              pw.SizedBox(height: 5),
              pw.Text('Average Completion Time: ${provider.averageCompletionTime}', style: const pw.TextStyle(fontSize: 16)),
              pw.SizedBox(height: 30),
              pw.Header(level: 1, text: 'Insights'),
              pw.Text(provider.generateInsightText().replaceAll('\n', '\n\n'), style: const pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 30),
              pw.Header(level: 1, text: 'Category Breakdown'),
              ...provider.detailedCategoryStats.entries.map((e) {
                final category = e.key;
                final data = e.value;
                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Text('- ${category.toString().split('.').last.toUpperCase()}: ${data['completed']} / ${data['total']} completed',
                      style: const pw.TextStyle(fontSize: 14)),
                );
              }),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'task_analytics.pdf');
  }

  Widget _buildSummarySection(TaskProvider provider) {
    return Row(
      children: [
        _buildSummaryItem('Total', provider.totalTasks.toString(), AppColors.primary),
        const SizedBox(width: 10),
        _buildSummaryItem('Done', provider.completedTasks.toString(), AppColors.success),
        const SizedBox(width: 10),
        _buildSummaryItem('Avg Time', provider.averageCompletionTime, AppColors.info),
      ],
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.card),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildChartContainer({required String title, required Widget chart}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          SizedBox(height: 200, child: chart),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildPieChart(TaskProvider provider) {
    return PieChart(
      PieChartData(
        sectionsSpace: 5,
        centerSpaceRadius: 40,
        sections: [
          PieChartSectionData(
            value: provider.completedTasks.toDouble(),
            color: AppColors.success,
            title: 'Done',
            radius: 50,
            titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          PieChartSectionData(
            value: provider.pendingTasks.toDouble(),
            color: AppColors.warning,
            title: 'Pending',
            radius: 50,
            titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          PieChartSectionData(
            value: provider.inProgressTasks.toDouble(),
            color: AppColors.info,
            title: 'In Progress',
            radius: 50,
            titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(TaskProvider provider) {
    final progress = provider.categoryProgress;
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 1.0,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 0: return const Text('Daily', style: TextStyle(color: AppColors.textDim, fontSize: 10));
                  case 1: return const Text('Weekly', style: TextStyle(color: AppColors.textDim, fontSize: 10));
                  case 2: return const Text('Monthly', style: TextStyle(color: AppColors.textDim, fontSize: 10));
                  case 3: return const Text('Yearly', style: TextStyle(color: AppColors.textDim, fontSize: 10));
                  default: return const Text('');
                }
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: [
          _makeBarGroup(0, progress[TaskCategory.daily] ?? 0, AppColors.accent2),
          _makeBarGroup(1, progress[TaskCategory.weekly] ?? 0, AppColors.info),
          _makeBarGroup(2, progress[TaskCategory.monthly] ?? 0, AppColors.primaryLight),
          _makeBarGroup(3, progress[TaskCategory.yearly] ?? 0, AppColors.accent1),
        ],
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 25,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 1.0,
            color: AppColors.card,
          ),
        ),
      ],
    );
  }

  Widget _buildTrendLineChart(TaskProvider provider) {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: 6,
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: provider.completionTrend,
            isCurved: true,
            color: AppColors.primary,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapContainer(BuildContext context, TaskProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Habit Heatmap', style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          HeatMap(
            datasets: provider.completionHeatmap,
            colorMode: ColorMode.opacity,
            showText: false,
            scrollable: true,
            colorsets: const {
              1: AppColors.success,
            },
            onClick: (value) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(value.toString())),
              );
            },
            textColor: AppColors.textMain,
            defaultColor: AppColors.card,
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildInsightText(TaskProvider provider) {
    final daily = provider.detailedCategoryStats[TaskCategory.daily]?['completed'] ?? 0;
    final dailyTotal = provider.detailedCategoryStats[TaskCategory.daily]?['total'] ?? 0;
    
    final monthly = provider.detailedCategoryStats[TaskCategory.monthly]?['completed'] ?? 0;
    final monthlyTotal = provider.detailedCategoryStats[TaskCategory.monthly]?['total'] ?? 0;
    
    double dRate = dailyTotal == 0 ? 0 : daily / dailyTotal;
    double mRate = monthlyTotal == 0 ? 0 : monthly / monthlyTotal;
    
    String insightText;
    if (dRate > mRate && (dRate - mRate) > 0.1) {
      insightText = "You focus more on Daily tasks than Monthly goals. Great consistency!";
    } else if (mRate > dRate && (mRate - dRate) > 0.1) {
      insightText = "You hit your Monthly milestones effectively. Don't forget daily habits!";
    } else if (dailyTotal == 0 && monthlyTotal == 0) {
      insightText = "Start adding tasks to see personalized insights.";
    } else {
      insightText = "You have a balanced approach across goal categories.";
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb, color: AppColors.primaryLight),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              insightText,
              style: const TextStyle(color: AppColors.textMain, fontSize: 14),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX();
  }
}
