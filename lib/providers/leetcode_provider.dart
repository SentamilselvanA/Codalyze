import 'package:flutter/foundation.dart';
import '../models/leetcode_model.dart';
import '../models/focus_area_model.dart';
import '../repositories/leetcode_repository.dart';
import '../services/leetcode_api_service.dart';
import '../services/backup_service.dart';

class LeetCodeProvider with ChangeNotifier {
  final LeetCodeRepository _repository = LeetCodeRepository();
  final LeetCodeApiService _apiService = LeetCodeApiService();
  
  LeetCodeProfile? _profile;
  List<LeetCodeQuestion> _questions = [];
  List<LeetCodeContest> _contests = [];
  List<LeetCodeSnapshot> _snapshots = [];
  List<FocusArea> _focusAreas = [];
  bool _isLoading = false;
  String? _error;

  LeetCodeProfile? get profile => _profile;
  List<LeetCodeQuestion> get questions => _questions;
  List<LeetCodeContest> get contests => _contests;
  List<LeetCodeSnapshot> get snapshots => _snapshots;
  List<FocusArea> get focusAreas => _focusAreas;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    await _repository.init();
    _loadData();
  }

  void _loadData() {
    _profile = _repository.getProfile();
    _questions = _repository.getAllQuestions();
    _contests = _repository.getContests();
    _snapshots = _repository.getSnapshots();
    _focusAreas = _repository.getFocusAreas();
    notifyListeners();
  }

  Future<void> syncProfile(String username) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newProfile = await _apiService.getProfile(username);
      if (newProfile != null) {
        await _repository.saveProfile(newProfile);
        
        // Also fetch contest history
        final history = await _apiService.fetchContestHistory(username);
        if (history != null) {
          final contests = history.map((c) => LeetCodeContest(
            id: c['contest']['title'],
            contestName: c['contest']['title'],
            rank: c['ranking'],
            ratingChange: 0, 
            date: DateTime.fromMillisecondsSinceEpoch(c['contest']['startTime'] * 1000),
            newRating: (c['rating'] as num).toDouble(),
          )).toList();
          await _repository.saveContests(contests);
        }

        // Add today's snapshot
        final snapshot = LeetCodeSnapshot(
          date: DateTime.now(),
          easySolved: newProfile.easySolved,
          mediumSolved: newProfile.mediumSolved,
          hardSolved: newProfile.hardSolved,
          rating: newProfile.currentRating,
        );
        await _repository.addSnapshot(snapshot);

        _loadData();
      } else {
        _error = "Could not find profile or API blocked. Try manual entry.";
      }
    } catch (e) {
      _error = "Sync failed: $e. Try manual entry.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveManualProfile(LeetCodeProfile profile) async {
    await _repository.saveProfile(profile);
    
    // Add initial snapshot
    final snapshot = LeetCodeSnapshot(
      date: DateTime.now(),
      easySolved: profile.easySolved,
      mediumSolved: profile.mediumSolved,
      hardSolved: profile.hardSolved,
      rating: profile.currentRating,
    );
    await _repository.addSnapshot(snapshot);
    
    _loadData();
  }

  Future<void> logout() async {
    // Clear all LeetCode data
    await _repository.saveProfile(LeetCodeProfile(username: '', lastSyncAt: DateTime.now()));
    await _repository.saveContests([]);
    // We might want to keep the question log since it's local
    _loadData();
  }

  // Question Log actions
  Future<void> logQuestion(LeetCodeQuestion question) async {
    await _repository.addQuestion(question);
    _loadData();
  }

  Future<void> updateQuestion(LeetCodeQuestion question) async {
    await _repository.updateQuestion(question);
    _loadData();
  }

  Future<void> deleteQuestion(String id) async {
    await _repository.deleteQuestion(id);
    _loadData();
  }

  // Analytics Helpers
  int get solvedToday => _questions.where((q) => 
    q.solvedAt.year == DateTime.now().year && 
    q.solvedAt.month == DateTime.now().month && 
    q.solvedAt.day == DateTime.now().day
  ).length;

  Map<LeetCodeDifficulty, int> get difficultyDistribution {
    return {
      LeetCodeDifficulty.easy: _questions.where((q) => q.difficulty == LeetCodeDifficulty.easy).length,
      LeetCodeDifficulty.medium: _questions.where((q) => q.difficulty == LeetCodeDifficulty.medium).length,
      LeetCodeDifficulty.hard: _questions.where((q) => q.difficulty == LeetCodeDifficulty.hard).length,
    };
  }

  Map<String, int> get topicStats {
    Map<String, int> stats = {};
    for (var q in _questions) {
      for (var tag in q.tags) {
        stats[tag] = (stats[tag] ?? 0) + 1;
      }
    }
    return stats;
  }

  // Focus Area actions
  Future<void> addFocusArea(FocusArea area) async {
    await _repository.addFocusArea(area);
    _loadData();
  }

  Future<void> updateFocusArea(FocusArea area) async {
    await _repository.updateFocusArea(area);
    _loadData();
  }

  Future<void> deleteFocusArea(String id) async {
    await _repository.deleteFocusArea(id);
    _loadData();
  }

  Future<void> toggleFocusAreaStatus(FocusArea area) async {
    final updated = area.copyWith(
      status: area.status == FocusAreaStatus.strong ? FocusAreaStatus.weak : FocusAreaStatus.strong,
      lastWorkedAt: DateTime.now(),
    );
    await updateFocusArea(updated);
  }

  List<String> get suggestedStrongAreas {
    final stats = topicStats;
    // Suggest topics where user solved 3 or more questions
    return stats.entries
        .where((e) => e.value >= 3)
        .map((e) => e.key)
        .where((topic) => !_focusAreas.any((fa) => fa.name == topic))
        .toList();
  }

  Future<void> exportToPdf() async {
    if (_profile == null) return;
    await BackupService().exportLeetCodeToPdf(_profile!, _questions);
  }

  List<Map<String, dynamic>> get achievements {
    List<Map<String, dynamic>> badges = [];
    
    // Solve count badges
    if (_questions.length >= 10) badges.add({'id': 'solve_10', 'title': 'Rising Star', 'desc': 'Solved 10 questions', 'icon': '⭐'});
    if (_questions.length >= 50) badges.add({'id': 'solve_50', 'title': 'Code Warrior', 'desc': 'Solved 50 questions', 'icon': '⚔️'});
    
    // Difficulty diversity
    final dist = difficultyDistribution;
    if (dist[LeetCodeDifficulty.easy]! > 0 && dist[LeetCodeDifficulty.medium]! > 0 && dist[LeetCodeDifficulty.hard]! > 0) {
      badges.add({'id': 'diversity', 'title': 'All-Rounder', 'desc': 'Solved all difficulties', 'icon': '🏆'});
    }
    
    // Topic diversity
    if (topicStats.length >= 5) {
      badges.add({'id': 'topics', 'title': 'Topic Explorer', 'desc': 'Solved 5+ topics', 'icon': '🗺️'});
    }

    return badges;
  }
}
