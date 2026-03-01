import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/coding_profile_model.dart';
import '../providers/coding_profile_provider.dart';
import '../utils/app_colors.dart';

class CodingProfileDetailScreen extends StatefulWidget {
  final CodingProfile profile;
  const CodingProfileDetailScreen({super.key, required this.profile});

  @override
  State<CodingProfileDetailScreen> createState() => _CodingProfileDetailScreenState();
}

class _CodingProfileDetailScreenState extends State<CodingProfileDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CodingProfileProvider>().refreshProfile(widget.profile.id);
    });
  }

  List<Color> get _platformGradient {
    switch (widget.profile.platform) {
      case CodingPlatform.leetcode: return [const Color(0xFFE65100), const Color(0xFFFF9100)];
      case CodingPlatform.codeforces: return [const Color(0xFF1565C0), const Color(0xFF42A5F5)];
      case CodingPlatform.codechef: return [const Color(0xFF5D4037), const Color(0xFFA1887F)];
      case CodingPlatform.skillrack: return [const Color(0xFF2E7D32), const Color(0xFF66BB6A)];
    }
  }

  Color get _accent => _platformGradient[0];

  IconData get _icon {
    switch (widget.profile.platform) {
      case CodingPlatform.leetcode: return Icons.code_rounded;
      case CodingPlatform.codeforces: return Icons.leaderboard_rounded;
      case CodingPlatform.codechef: return Icons.restaurant_menu_rounded;
      case CodingPlatform.skillrack: return Icons.school_rounded;
    }
  }

  List<Color> _metricGradient(int i) {
    const palettes = [
      [Color(0xFF4A148C), Color(0xFF7B1FA2)],
      [Color(0xFF006064), Color(0xFF00BFA5)],
      [Color(0xFFBF360C), Color(0xFFE64A19)],
      [Color(0xFF01579B), Color(0xFF0288D1)],
      [Color(0xFF880E4F), Color(0xFFD81B60)],
      [Color(0xFF33691E), Color(0xFF7CB342)],
      [Color(0xFF4E342E), Color(0xFF8D6E63)],
    ];
    return palettes[i % palettes.length];
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CodingProfileProvider>();
    final data = provider.profileData[widget.profile.id];
    final isLoading = provider.isLoading;
    final hasError = data != null && data['error'] != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async => provider.refreshProfile(widget.profile.id),
        color: _accent,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildHeroAppBar(data, hasError, isLoading),
            SliverToBoxAdapter(child: _buildContent(data, isLoading, hasError)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroAppBar(dynamic data, bool hasError, bool isLoading) {
    final lastUpdated = data?['lastUpdated'] != null
        ? DateFormat.jm().format(DateTime.fromMillisecondsSinceEpoch(data['lastUpdated']))
        : null;

    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: _accent,
      foregroundColor: Colors.white,
      actions: [
        if (isLoading)
          const Padding(padding: EdgeInsets.all(16), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
        else
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: () => context.read<CodingProfileProvider>().refreshProfile(widget.profile.id),
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: hasError ? [Colors.red.shade900, Colors.red.shade700] : _platformGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 46, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), shape: BoxShape.circle),
                    child: Icon(_icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: 6),
                  Text(widget.profile.username, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(widget.profile.platform.name.toUpperCase(), style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11, letterSpacing: 2)),
                  if (data != null && !hasError) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(data['primaryValue']?.toString() ?? '—', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          Text(data['primaryLabel'] ?? '', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12)),
                        ],
                      ),
                    ),
                    if (lastUpdated != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('Synced at $lastUpdated', style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 10)),
                      ),
                  ],
                  if (hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text('Error: ${data?['error']}', style: const TextStyle(color: Colors.orangeAccent, fontSize: 12), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(dynamic data, bool isLoading, bool hasError) {
    if (isLoading && data == null) {
      return SizedBox(
        height: 300,
        child: Center(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: _accent),
            const SizedBox(height: 12),
            const Text('Fetching live data...', style: TextStyle(color: AppColors.textDim)),
          ],
        )),
      );
    }

    if (data == null) {
      return SizedBox(
        height: 300,
        child: Center(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 64, color: _accent.withOpacity(0.4)),
            const SizedBox(height: 12),
            const Text('Pull to refresh', style: TextStyle(color: AppColors.textDim)),
          ],
        )),
      );
    }

    if (hasError) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
              ),
              child: Row(children: [
                const Icon(Icons.error_outline, color: Colors.redAccent),
                const SizedBox(width: 12),
                Expanded(child: Text(data['error']?.toString() ?? 'Unknown error', style: const TextStyle(color: Colors.redAccent))),
              ]),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(backgroundColor: _accent, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () => context.read<CodingProfileProvider>().refreshProfile(widget.profile.id),
              ),
            ),
          ],
        ),
      );
    }

    final Map<String, dynamic> secondary = (data['secondary'] as Map<String, dynamic>?) ?? {};
    // Remove _contestHistory from display (it's embedded JSON for chart)
    final displayMetrics = Map<String, dynamic>.fromEntries(
      secondary.entries.where((e) => !e.key.startsWith('_')),
    );

    // Parse contest history for LeetCode and CodeChef
    List<Map<String, dynamic>>? contestHistory;
    if ((widget.profile.platform == CodingPlatform.leetcode ||
         widget.profile.platform == CodingPlatform.codechef) &&
        secondary['_contestHistory'] != null) {
      try {
        contestHistory = (jsonDecode(secondary['_contestHistory'] as String) as List)
            .cast<Map<String, dynamic>>();
      } catch (_) {}
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isLoading)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(color: _accent, backgroundColor: _accent.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
            ),

          // Contest Rating Chart (LeetCode only)
          if (contestHistory != null && contestHistory.isNotEmpty) ...[
            _buildSectionHeader('Contest Rating History'),
            const SizedBox(height: 12),
            _buildContestChart(contestHistory),
            const SizedBox(height: 24),
          ],

          // Stats Grid
          if (displayMetrics.isNotEmpty) ...[
            _buildSectionHeader('Detailed Statistics'),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.7,
              ),
              itemCount: displayMetrics.length,
              itemBuilder: (context, i) {
                final key = displayMetrics.keys.elementAt(i);
                final val = displayMetrics[key]?.toString() ?? '—';
                return _buildMetricCard(key, val, i).animate().fadeIn(delay: (i * 70).ms).slideY(begin: 0.15);
              },
            ),
          ],

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: _accent, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(color: AppColors.textMain, fontSize: 17, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildContestChart(List<Map<String, dynamic>> history) {
    if (history.isEmpty) return const SizedBox.shrink();

    final points = history.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value['rating'] as int).toDouble())).toList();
    final ratings = history.map((h) => (h['rating'] as int).toDouble()).toList();
    final minY = (ratings.reduce(math.min) - 80).clamp(0, double.infinity).toDouble();
    final maxY = ratings.reduce(math.max) + 80;
    final maxRating = ratings.reduce(math.max).toInt();
    final minRating = ratings.reduce(math.min).toInt();
    final latestRating = ratings.last.toInt();

    // Year labels from start and end contest
    final startYear = DateTime.fromMillisecondsSinceEpoch((history.first['startTime'] as int) * 1000).year;
    final endYear = DateTime.fromMillisecondsSinceEpoch((history.last['startTime'] as int) * 1000).year;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header stats row
          Row(
            children: [
              _contestStat('Contest Rating', latestRating.toString()),
              const SizedBox(width: 24),
              _contestStat('Best', maxRating.toString(), color: Colors.greenAccent),
              const SizedBox(width: 24),
              _contestStat('Contests', history.length.toString()),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawHorizontalLine: true,
                  drawVerticalLine: false,
                  horizontalInterval: ((maxY - minY) / 4).clamp(50, 500),
                  getDrawingHorizontalLine: (v) => FlLine(color: Colors.white.withOpacity(0.07), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: history.length > 1,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        // Only show first and last label
                        if (idx == 0) return Text(startYear.toString(), style: const TextStyle(color: AppColors.textDim, fontSize: 10));
                        if (idx == history.length - 1) return Text(endYear.toString(), style: const TextStyle(color: AppColors.textDim, fontSize: 10));
                        return const SizedBox.shrink();
                      },
                      reservedSize: 24,
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.card,
                    getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
                      s.y.toInt().toString(),
                      TextStyle(color: _accent, fontWeight: FontWeight.bold, fontSize: 12),
                    )).toList(),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: points,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: _accent,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: history.length < 20,
                      getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                        radius: 3,
                        color: _accent,
                        strokeWidth: 1.5,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [_accent.withOpacity(0.3), _accent.withOpacity(0.0)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Min: $minRating', style: TextStyle(color: _accent.withOpacity(0.7), fontSize: 10)),
              Text('Max: $maxRating', style: TextStyle(color: _accent.withOpacity(0.7), fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contestStat(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
        Text(value, style: TextStyle(color: color ?? AppColors.textMain, fontSize: 22, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, int colorIndex) {
    final colors = _metricGradient(colorIndex);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: colors[1].withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10)),
        ],
      ),
    );
  }
}
