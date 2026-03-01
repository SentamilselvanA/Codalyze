import 'package:hive/hive.dart';

part 'coding_profile_model.g.dart';

@HiveType(typeId: 12)
enum CodingPlatform {
  @HiveField(0)
  leetcode,
  @HiveField(1)
  codechef,
  @HiveField(2)
  codeforces,
  @HiveField(3)
  skillrack,
}

@HiveType(typeId: 13)
class CodingProfile extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final CodingPlatform platform;

  @HiveField(2)
  final String username;

  @HiveField(3)
  bool isActive;

  @HiveField(4)
  final DateTime addedAt;

  @HiveField(5)
  DateTime? lastSyncAt;

  @HiveField(6)
  String status; // 'ok', 'error', or 'pending'

  @HiveField(7)
  String? cachedStatsJson; // JSON string of last successful API response

  CodingProfile({
    required this.id,
    required this.platform,
    required this.username,
    this.isActive = true,
    required this.addedAt,
    this.lastSyncAt,
    this.status = 'pending',
    this.cachedStatsJson,
  });

  CodingProfile copyWith({
    bool? isActive,
    DateTime? lastSyncAt,
    String? status,
    String? cachedStatsJson,
  }) {
    return CodingProfile(
      id: id,
      platform: platform,
      username: username,
      isActive: isActive ?? this.isActive,
      addedAt: addedAt,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      status: status ?? this.status,
      cachedStatsJson: cachedStatsJson ?? this.cachedStatsJson,
    );
  }
}
