import 'package:hive/hive.dart';
import '../models/leetcode_model.dart';
import '../models/focus_area_model.dart';

class LeetCodeRepository {
  static const String _profileBoxName = 'leetcode_profile';
  static const String _questionsBoxName = 'leetcode_questions';
  static const String _contestsBoxName = 'leetcode_contests';
  static const String _snapshotsBoxName = 'leetcode_snapshots';
  static const String _focusAreasBoxName = 'leetcode_focus_areas';

  Box<LeetCodeProfile>? _profileBox;
  Box<LeetCodeQuestion>? _questionsBox;
  Box<LeetCodeContest>? _contestsBox;
  Box<LeetCodeSnapshot>? _snapshotsBox;
  Box<FocusArea>? _focusAreasBox;

  Future<void> init() async {
    _profileBox = await Hive.openBox<LeetCodeProfile>(_profileBoxName);
    _questionsBox = await Hive.openBox<LeetCodeQuestion>(_questionsBoxName);
    _contestsBox = await Hive.openBox<LeetCodeContest>(_contestsBoxName);
    _snapshotsBox = await Hive.openBox<LeetCodeSnapshot>(_snapshotsBoxName);
    _focusAreasBox = await Hive.openBox<FocusArea>(_focusAreasBoxName);
  }

  // Profile
  LeetCodeProfile? getProfile() {
    if (_profileBox == null || _profileBox!.isEmpty) return null;
    return _profileBox!.values.first;
  }

  Future<void> saveProfile(LeetCodeProfile profile) async {
    await _profileBox?.clear();
    await _profileBox?.add(profile);
  }

  // Questions
  List<LeetCodeQuestion> getAllQuestions() {
    return _questionsBox?.values.toList() ?? [];
  }

  Future<void> addQuestion(LeetCodeQuestion question) async {
    await _questionsBox?.put(question.id, question);
  }

  Future<void> updateQuestion(LeetCodeQuestion question) async {
    await _questionsBox?.put(question.id, question);
  }

  Future<void> deleteQuestion(String id) async {
    await _questionsBox?.delete(id);
  }

  // Contests
  List<LeetCodeContest> getContests() {
    final list = _contestsBox?.values.toList() ?? [];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveContests(List<LeetCodeContest> contests) async {
    await _contestsBox?.clear();
    await _contestsBox?.addAll(contests);
  }

  // Snapshots
  List<LeetCodeSnapshot> getSnapshots() {
    final list = _snapshotsBox?.values.toList() ?? [];
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  Future<void> addSnapshot(LeetCodeSnapshot snapshot) async {
    // Keep only one snapshot per day
    final dateKey = '${snapshot.date.year}-${snapshot.date.month}-${snapshot.date.day}';
    await _snapshotsBox?.put(dateKey, snapshot);
  }

  // Focus Areas
  List<FocusArea> getFocusAreas() {
    return _focusAreasBox?.values.toList() ?? [];
  }

  Future<void> addFocusArea(FocusArea area) async {
    await _focusAreasBox?.put(area.id, area);
  }

  Future<void> updateFocusArea(FocusArea area) async {
    await _focusAreasBox?.put(area.id, area);
  }

  Future<void> deleteFocusArea(String id) async {
    await _focusAreasBox?.delete(id);
  }
}
