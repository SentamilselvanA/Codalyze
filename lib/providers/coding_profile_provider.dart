import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/coding_profile_model.dart';
import '../services/coding_api_service.dart';

class CodingProfileProvider with ChangeNotifier {
  late Box<CodingProfile> _profileBox;
  final CodingApiService _apiService = CodingApiService();
  
  List<CodingProfile> _profiles = [];
  bool _isLoading = false;
  Map<String, dynamic> _profileData = {};

  List<CodingProfile> get profiles => _profiles;
  List<CodingProfile> get activeProfiles => _profiles.where((p) => p.isActive).toList();
  bool get isLoading => _isLoading;
  Map<String, dynamic> get profileData => _profileData;

  Future<void> init() async {
    _profileBox = await Hive.openBox<CodingProfile>('coding_profiles_box');
    _loadProfiles();
  }

  void _loadProfiles() {
    _profiles = _profileBox.values.toList();
    // Load cached stats into memory so data survives app restarts
    for (var profile in _profiles) {
      if (profile.cachedStatsJson != null) {
        try {
          _profileData[profile.id] = jsonDecode(profile.cachedStatsJson!);
        } catch (e) {
          debugPrint('Failed to parse cached stats for ${profile.username}: $e');
        }
      }
    }
    notifyListeners();
  }

  Future<void> addProfile(CodingPlatform platform, String username) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final profile = CodingProfile(
      id: id,
      platform: platform,
      username: username,
      addedAt: DateTime.now(),
    );
    await _profileBox.put(id, profile);
    _loadProfiles();
    await refreshProfile(id);
  }

  Future<void> updateProfile(CodingProfile profile) async {
    await _profileBox.put(profile.id, profile);
    _loadProfiles();
  }

  Future<void> deleteProfile(String id) async {
    await _profileBox.delete(id);
    _loadProfiles();
    _profileData.remove(id);
    notifyListeners();
  }

  Future<void> toggleProfileActive(String id) async {
    final profile = _profileBox.get(id);
    if (profile != null) {
      profile.isActive = !profile.isActive;
      await profile.save();
      _loadProfiles();
    }
  }

  Future<void> refreshProfile(String id) async {
    final profile = _profileBox.get(id);
    if (profile == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      dynamic data;
      switch (profile.platform) {
        case CodingPlatform.leetcode:
          data = await _apiService.fetchLeetCodeStats(profile.username);
          break;
        case CodingPlatform.codeforces:
          data = await _apiService.fetchCodeforcesStats(profile.username);
          break;
        case CodingPlatform.codechef:
          data = await _apiService.fetchCodeChefStats(profile.username);
          break;
        case CodingPlatform.skillrack:
          data = await _apiService.fetchSkillRackStats(profile.username);
          break;
      }

      if (data != null && data['error'] == null) {
        _profileData[id] = data;
        profile.lastSyncAt = DateTime.now();
        profile.status = 'ok';
        profile.cachedStatsJson = jsonEncode(data); // persist to Hive
      } else {
        // If there's an error, keep the cached data in memory but update status
        if (!_profileData.containsKey(id)) {
          _profileData[id] = data ?? {'error': 'Unknown error occurred'};
        } else {
          // just augment the existing map with the new error message for UI to show
          _profileData[id]['error'] = data?['error'] ?? 'Unknown error occurred';
        }
        profile.status = 'error';
      }
      await profile.save();
    } catch (e) {
      debugPrint('Error refreshing profile $id: $e');
      profile.status = 'error';
      await profile.save();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshAllActive() async {
    final active = activeProfiles;
    if (active.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    await Future.wait(active.map((p) => refreshProfile(p.id)));

    _isLoading = false;
    notifyListeners();
  }
}
