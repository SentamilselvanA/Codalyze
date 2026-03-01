import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/coding_profile_model.dart';
import '../providers/coding_profile_provider.dart';
import '../services/coding_api_service.dart';
import '../utils/app_colors.dart';
import 'coding_profile_detail_screen.dart';

class CodingAnalyticsPage extends StatefulWidget {
  const CodingAnalyticsPage({super.key});

  @override
  State<CodingAnalyticsPage> createState() => _CodingAnalyticsPageState();
}

class _CodingAnalyticsPageState extends State<CodingAnalyticsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CodingApiService _apiService = CodingApiService();

  // Compare Tab State
  CodingPlatform _comparePlatform = CodingPlatform.leetcode;
  final TextEditingController _user1Controller = TextEditingController();
  final TextEditingController _user2Controller = TextEditingController();
  bool _isComparing = false;
  dynamic _compareResult1;
  dynamic _compareResult2;
  String? _compareError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _user1Controller.dispose();
    _user2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.orange,
            labelColor: Colors.orange,
            unselectedLabelColor: AppColors.textDim,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Compare'),
              Tab(text: 'Platforms'),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildCompareTab(),
          _buildPlatformsTab(context),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return Consumer<CodingProfileProvider>(
      builder: (context, provider, child) {
        final active = provider.activeProfiles;
        if (active.isEmpty) {
          return _buildEmptyState('No active profiles. Go to Profile tab to add them!');
        }

        return RefreshIndicator(
          onRefresh: () => provider.refreshAllActive(),
          color: Colors.orange,
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: active.length,
            itemBuilder: (context, index) {
              final profile = active[index];
              final data = provider.profileData[profile.id];
              return _PlatformSummaryCard(profile: profile, data: data)
                  .animate()
                  .fadeIn(delay: (index * 100).ms)
                  .slideY(begin: 0.1);
            },
          ),
        );
      },
    );
  }

  Widget _buildCompareTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildCompareInputs(),
          const SizedBox(height: 25),
          if (_isComparing)
            const Center(child: CircularProgressIndicator(color: Colors.orange))
          else if (_compareError != null)
            _buildErrorCard(_compareError!)
          else if (_compareResult1 != null && _compareResult2 != null)
            _buildCompareResults()
          else
            _buildCompareInitialState(),
        ],
      ),
    );
  }

  Widget _buildCompareInputs() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<CodingPlatform>(
                value: _comparePlatform,
                dropdownColor: AppColors.surface,
                isExpanded: true,
                items: CodingPlatform.values.map((p) {
                  return DropdownMenuItem(value: p, child: Text(p.name.toUpperCase(), style: const TextStyle(color: AppColors.textMain)));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _comparePlatform = val;
                      _compareResult1 = null;
                      _compareResult2 = null;
                      _compareError = null;
                    });
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _user1Controller,
                  style: const TextStyle(color: AppColors.textMain),
                  decoration: const InputDecoration(labelText: 'Username 1', labelStyle: TextStyle(fontSize: 12)),
                ),
              ),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Icon(Icons.compare_arrows, color: Colors.orange)),
              Expanded(
                child: TextField(
                  controller: _user2Controller,
                  style: const TextStyle(color: AppColors.textMain),
                  decoration: const InputDecoration(labelText: 'Username 2', labelStyle: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _performComparison,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 15)),
              child: const Text('Compare Now'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performComparison() async {
    final u1 = _user1Controller.text.trim();
    final u2 = _user2Controller.text.trim();
    if (u1.isEmpty || u2.isEmpty) return;

    setState(() {
      _isComparing = true;
      _compareError = null;
      _compareResult1 = null;
      _compareResult2 = null;
    });

    try {
      final res1 = await _apiService.fetchProfileStats(_comparePlatform, u1);
      final res2 = await _apiService.fetchProfileStats(_comparePlatform, u2);

      setState(() {
        _compareResult1 = res1;
        _compareResult2 = res2;
        _isComparing = false;
        
        if (res1 == null || res2 == null) {
          _compareError = "Failed to reach server.";
        } else if (res1['error'] != null || res2['error'] != null) {
          _compareError = "Error: ${res1['error'] ?? ''} | ${res2['error'] ?? ''}";
        }
      });
    } catch (e) {
      setState(() {
        _isComparing = false;
        _compareError = "Network Error: $e";
      });
    }
  }

  Widget _buildCompareResults() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _userCompareHeader(_user1Controller.text)),
            const Text(' VS ', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
            Expanded(child: _userCompareHeader(_user2Controller.text)),
          ],
        ),
        const SizedBox(height: 20),
        _buildMetricTable(),
      ],
    ).animate().fadeIn();
  }

  Widget _userCompareHeader(String username) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
      child: Text(username, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildMetricTable() {
    List<Widget> rows = [];
    
    // Add Primary Metric row
    rows.add(_metricRow(
      _compareResult1!['primaryLabel'] ?? 'Metric', 
      _compareResult1!['primaryValue'], 
      _compareResult2!['primaryValue']
    ));

    // Add Secondary Metric rows dynamically
    final s1 = _compareResult1!['secondary'] as Map<String, dynamic>? ?? {};
    final s2 = _compareResult2!['secondary'] as Map<String, dynamic>? ?? {};
    
    // Get unique keys across both result maps
    final keys = {...s1.keys, ...s2.keys}.toList();
    
    for (var key in keys) {
      rows.add(_metricRow(key, s1[key], s2[key]));
    }
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)),
      child: Column(children: rows),
    );
  }

  Widget _metricRow(String label, dynamic val1, dynamic val2) {
    // Attempt parsing numeric values for highlighting
    double? num1 = double.tryParse(val1?.toString() ?? '');
    double? num2 = double.tryParse(val2?.toString() ?? '');

    bool win1 = false;
    bool win2 = false;
    if (num1 != null && num2 != null) {
      if (num1 != num2) {
        win1 = num1 > num2;
        win2 = num2 > num1;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(val1?.toString() ?? '-', textAlign: TextAlign.center, style: TextStyle(color: win1 ? Colors.greenAccent : AppColors.textMain, fontWeight: win1 ? FontWeight.bold : FontWeight.normal))),
          Expanded(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDim, fontSize: 12))),
          Expanded(child: Text(val2?.toString() ?? '-', textAlign: TextAlign.center, style: TextStyle(color: win2 ? Colors.greenAccent : AppColors.textMain, fontWeight: win2 ? FontWeight.bold : FontWeight.normal))),
        ],
      ),
    );
  }

  Widget _buildPlatformsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _platformTile(context, CodingPlatform.leetcode, Icons.code, Colors.orange),
        _platformTile(context, CodingPlatform.codeforces, Icons.assessment, Colors.blue),
        _platformTile(context, CodingPlatform.codechef, Icons.restaurant_menu, Colors.brown),
        _platformTile(context, CodingPlatform.skillrack, Icons.school, Colors.green),
      ],
    );
  }

  Widget _platformTile(BuildContext context, CodingPlatform platform, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(platform.name.toUpperCase(), style: const TextStyle(color: AppColors.textMain)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textDim),
        tileColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        onTap: () {
          // Future enhancement: Open a filtered list of only this platform's profiles.
          // For now, switch back to the Overview tab so they can see their profiles.
          DefaultTabController.of(context).animateTo(0);
        },
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDim)),
      ),
    );
  }

  Widget _buildErrorCard(String err) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(err, style: const TextStyle(color: Colors.redAccent)),
    );
  }

  Widget _buildCompareInitialState() {
    return const Padding(
      padding: EdgeInsets.only(top: 50),
      child: Opacity(opacity: 0.3, child: Icon(Icons.compare_arrows, size: 100, color: Colors.orange)),
    );
  }
}

class _PlatformSummaryCard extends StatelessWidget {
  final CodingProfile profile;
  final dynamic data;
  const _PlatformSummaryCard({required this.profile, this.data});

  List<Color> get _gradient {
    switch (profile.platform) {
      case CodingPlatform.leetcode: return [const Color(0xFFE65100), const Color(0xFFFF9100)];
      case CodingPlatform.codeforces: return [const Color(0xFF1565C0), const Color(0xFF42A5F5)];
      case CodingPlatform.codechef: return [const Color(0xFF5D4037), const Color(0xFFA1887F)];
      case CodingPlatform.skillrack: return [const Color(0xFF2E7D32), const Color(0xFF66BB6A)];
    }
  }

  Color get _accentColor => _gradient[0];

  IconData get _icon {
    switch (profile.platform) {
      case CodingPlatform.leetcode: return Icons.code_rounded;
      case CodingPlatform.codeforces: return Icons.leaderboard_rounded;
      case CodingPlatform.codechef: return Icons.restaurant_menu_rounded;
      case CodingPlatform.skillrack: return Icons.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = data != null && data['error'] != null;
    final hasData = data != null && !hasError;
    final Map<String, dynamic> secondary = hasData ? (data['secondary'] as Map<String, dynamic>? ?? {}) : {};
    final previewMetrics = secondary.entries.take(3).toList();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CodingProfileDetailScreen(profile: profile)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: hasError
                ? [Colors.red.shade900, Colors.red.shade700]
                : [_gradient[0].withOpacity(0.15), _gradient[1].withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: hasError ? Colors.red.withOpacity(0.4) : _accentColor.withOpacity(0.3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: _gradient),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.username,
                          style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          profile.platform.name.toUpperCase(),
                          style: TextStyle(color: _accentColor, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.5),
                        ),
                      ],
                    ),
                  ),
                  if (profile.lastSyncAt != null)
                    Text(_timeAgo(profile.lastSyncAt!), style: const TextStyle(color: AppColors.textDim, fontSize: 10)),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, color: _accentColor, size: 18),
                ],
              ),
              const SizedBox(height: 16),
              // Data Section
              if (data == null)
                const Text('Tap to load data', style: TextStyle(color: AppColors.textDim, fontSize: 13))
              else if (hasError)
                Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${data['error']}', style: const TextStyle(color: Colors.redAccent, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                )
              else ...[
                // Primary stat highlighted
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: _gradient),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        data['primaryValue']?.toString() ?? '—',
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        data['primaryLabel'] ?? '',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (previewMetrics.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: previewMetrics.map((entry) => Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.value?.toString() ?? '—',
                            style: TextStyle(color: _accentColor, fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(entry.key, style: const TextStyle(color: AppColors.textDim, fontSize: 10)),
                        ],
                      ),
                    )).toList(),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
