import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'leetcode_model.g.dart';

@HiveType(typeId: 6)
enum LeetCodeDifficulty {
  @HiveField(0)
  easy,
  @HiveField(1)
  medium,
  @HiveField(2)
  hard,
}

@HiveType(typeId: 7)
enum LeetCodeQuestionStatus {
  @HiveField(0)
  solved,
  @HiveField(1)
  revisit,
  @HiveField(2)
  attempted,
}

@HiveType(typeId: 8)
class LeetCodeQuestion extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String? link;
  @HiveField(3)
  LeetCodeDifficulty difficulty;
  @HiveField(4)
  List<String> tags;
  @HiveField(5)
  LeetCodeQuestionStatus status;
  @HiveField(6)
  String notes;
  @HiveField(7)
  int timeTakenMinutes;
  @HiveField(8)
  int attempts;
  @HiveField(9)
  DateTime solvedAt;
  @HiveField(10)
  bool isBookmarked;

  LeetCodeQuestion({
    required this.id,
    required this.title,
    this.link,
    required this.difficulty,
    this.tags = const [],
    this.status = LeetCodeQuestionStatus.solved,
    this.notes = '',
    this.timeTakenMinutes = 0,
    this.attempts = 1,
    required this.solvedAt,
    this.isBookmarked = false,
  });

  factory LeetCodeQuestion.create({
    required String title,
    String? link,
    LeetCodeDifficulty difficulty = LeetCodeDifficulty.medium,
    List<String> tags = const [],
    String notes = '',
    int timeTakenMinutes = 0,
    int attempts = 1,
  }) {
    return LeetCodeQuestion(
      id: const Uuid().v4(),
      title: title,
      link: link,
      difficulty: difficulty,
      tags: tags,
      notes: notes,
      timeTakenMinutes: timeTakenMinutes,
      attempts: attempts,
      solvedAt: DateTime.now(),
    );
  }

  LeetCodeQuestion copyWith({
    String? title,
    String? link,
    LeetCodeDifficulty? difficulty,
    List<String>? tags,
    LeetCodeQuestionStatus? status,
    String? notes,
    int? timeTakenMinutes,
    int? attempts,
    DateTime? solvedAt,
    bool? isBookmarked,
  }) {
    return LeetCodeQuestion(
      id: id,
      title: title ?? this.title,
      link: link ?? this.link,
      difficulty: difficulty ?? this.difficulty,
      tags: tags ?? List.from(this.tags),
      status: status ?? this.status,
      notes: notes ?? this.notes,
      timeTakenMinutes: timeTakenMinutes ?? this.timeTakenMinutes,
      attempts: attempts ?? this.attempts,
      solvedAt: solvedAt ?? this.solvedAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

@HiveType(typeId: 9)
class LeetCodeContest extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  String contestName;
  @HiveField(2)
  int rank;
  @HiveField(3)
  double ratingChange;
  @HiveField(4)
  DateTime date;
  @HiveField(5)
  double? newRating;

  LeetCodeContest({
    required this.id,
    required this.contestName,
    required this.rank,
    required this.ratingChange,
    required this.date,
    this.newRating,
  });
}

@HiveType(typeId: 10)
class LeetCodeProfile extends HiveObject {
  @HiveField(0)
  String username;
  @HiveField(1)
  int totalSolved;
  @HiveField(2)
  int easySolved;
  @HiveField(3)
  int mediumSolved;
  @HiveField(4)
  int hardSolved;
  @HiveField(5)
  double currentRating;
  @HiveField(6)
  double peakRating;
  @HiveField(7)
  int globalRanking;
  @HiveField(8)
  int streak;
  @HiveField(9)
  DateTime lastSyncAt;
  @HiveField(10)
  int activeDays;

  LeetCodeProfile({
    required this.username,
    this.totalSolved = 0,
    this.easySolved = 0,
    this.mediumSolved = 0,
    this.hardSolved = 0,
    this.currentRating = 0,
    this.peakRating = 0,
    this.globalRanking = 0,
    this.streak = 0,
    this.activeDays = 0,
    required this.lastSyncAt,
  });
}

@HiveType(typeId: 11)
class LeetCodeSnapshot extends HiveObject {
  @HiveField(0)
  DateTime date;
  @HiveField(1)
  int easySolved;
  @HiveField(2)
  int mediumSolved;
  @HiveField(3)
  int hardSolved;
  @HiveField(4)
  double rating;

  LeetCodeSnapshot({
    required this.date,
    required this.easySolved,
    required this.mediumSolved,
    required this.hardSolved,
    this.rating = 0,
  });
}
