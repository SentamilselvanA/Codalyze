import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/leetcode_model.dart';

class LeetCodeApiService {
  static const String _graphQLUrl = 'https://leetcode.com/graphql';
  static const String _statsApiUrl = 'https://leetcode-stats-api.herokuapp.com/';

  // Proxy URLs for Web/CORS fix
  static const String _proxyGraphQLUrl = 'http://localhost:3000/api/leetcode/graphql';
  static const String _proxyStatsApiUrl = 'http://localhost:3000/api/leetcode/stats/';

  String get _currentGraphQLUrl => kIsWeb ? _proxyGraphQLUrl : _graphQLUrl;
  String get _currentStatsApiUrl => kIsWeb ? _proxyStatsApiUrl : _statsApiUrl;

  Future<Map<String, dynamic>?> fetchUserStats(String username) async {
    final query = '''
    {
      matchedUser(username: "$username") {
        username
        submitStats: submitStatsGlobal {
          acSubmissionNum {
            difficulty
            count
          }
        }
        profile {
          ranking
          userAvatar
          realName
        }
        userCalendar {
          activeYears
          streak
          totalActiveDays
        }
      }
      userContestRanking(username: "$username") {
        attendedContestsCount
        rating
        globalRanking
        topPercentage
      }
    }
    ''';

    try {
      final response = await http.post(
        Uri.parse(_currentGraphQLUrl),
        headers: {
          'Content-Type': 'application/json',
          if (!kIsWeb) ...{
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36',
            'Origin': 'https://leetcode.com',
            'Referer': 'https://leetcode.com',
          }
        },
        body: jsonEncode({'query': query}),
      );

      print('LeetCode Stats Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['errors'] != null) return null;
        return data['data'];
      }
    } catch (e) {
      print('LeetCode API Error: $e');
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> fetchContestHistory(String username) async {
    final query = '''
    {
      userContestRankingHistory(username: "$username") {
        attended
        rating
        ranking
        contest {
          title
          startTime
        }
      }
    }
    ''';

    try {
      final response = await http.post(
        Uri.parse(_currentGraphQLUrl),
        headers: {
          'Content-Type': 'application/json',
          if (!kIsWeb) ...{
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36',
            'Origin': 'https://leetcode.com',
            'Referer': 'https://leetcode.com',
          }
        },
        body: jsonEncode({'query': query}),
      );

      print('LeetCode Contest Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['errors'] != null) return null;
        final history = data['data']['userContestRankingHistory'] as List;
        return history.where((c) => c['attended'] == true).cast<Map<String, dynamic>>().toList();
      }
    } catch (e) {
      print('LeetCode Contest API Error: $e');
    }
    return null;
  }

  Future<LeetCodeProfile?> getProfile(String username) async {
    Map<String, dynamic>? stats = await fetchUserStats(username);
    
    // Fallback for Web/CORS or failed primary API
    if (stats == null || stats['matchedUser'] == null) {
      print('LeetCode Sync: Primary API failed. Attempting fallback...');
      return _getProfileFromFallback(username);
    }

    try {
      final user = stats['matchedUser'];
      final contest = stats['userContestRanking'];
      final submitStats = user['submitStats']['acSubmissionNum'] as List;

      int easy = 0, medium = 0, hard = 0, total = 0;
      for (var stat in submitStats) {
        if (stat['difficulty'] == 'Easy') easy = stat['count'];
        if (stat['difficulty'] == 'Medium') medium = stat['count'];
        if (stat['difficulty'] == 'Hard') hard = stat['count'];
        if (stat['difficulty'] == 'All') total = stat['count'];
      }

      return LeetCodeProfile(
        username: username,
        totalSolved: total,
        easySolved: easy,
        mediumSolved: medium,
        hardSolved: hard,
        currentRating: contest != null ? (contest['rating'] as num).toDouble() : 0.0,
        globalRanking: user['profile']['ranking'] ?? 0,
        streak: user['userCalendar']?['streak'] ?? 0,
        activeDays: user['userCalendar']?['totalActiveDays'] ?? 0,
        lastSyncAt: DateTime.now(),
      );
    } catch (e) {
      print('LeetCode Parse Error: $e');
      return _getProfileFromFallback(username);
    }
  }

  Future<List<LeetCodeProfile?>> getCompareProfiles(String user1, String user2) async {
    return await Future.wait([
      getProfile(user1),
      getProfile(user2),
    ]);
  }

  Future<LeetCodeProfile?> _getProfileFromFallback(String username) async {
    try {
      // Using a publicly available LeetCode stats API
      final url = kIsWeb ? '$_currentStatsApiUrl$username' : 'https://leetcode-stats-api.herokuapp.com/$username';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return LeetCodeProfile(
            username: username,
            totalSolved: data['totalSolved'],
            easySolved: data['easySolved'],
            mediumSolved: data['mediumSolved'],
            hardSolved: data['hardSolved'],
            currentRating: 0.0, // This API doesn't provide rating
            globalRanking: data['ranking'] ?? 0,
            lastSyncAt: DateTime.now(),
          );
        }
      }
    } catch (e) {
      print('Fallback LeetCode API Error: $e');
    }
    return null;
  }
}
