import 'dart:convert';
import '../models/attempt.dart';
import '../models/skill_rating.dart';
import '../models/review_schedule.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  // In-memory storage (gerçek uygulamada SharedPreferences veya SQLite)
  final List<Attempt> _attempts = [];
  final Map<String, ReviewSchedule> _reviewSchedules = {};
  SkillRating _skillRating = SkillRating.initial();
  bool _placementTestCompleted = false;

  // Attempts
  Future<void> saveAttempt(Attempt attempt) async {
    _attempts.add(attempt);
  }

  Future<List<Attempt>> getAllAttempts() async {
    return List.from(_attempts);
  }

  Future<List<Attempt>> getAttemptsByQuestionId(String questionId) async {
    return _attempts.where((a) => a.questionId == questionId).toList();
  }

  // Skill Rating
  Future<void> saveSkillRating(SkillRating rating) async {
    _skillRating = rating;
  }

  Future<SkillRating> getSkillRating() async {
    return _skillRating;
  }

  // Review Schedules
  Future<void> saveReviewSchedule(ReviewSchedule schedule) async {
    _reviewSchedules[schedule.questionId] = schedule;
  }

  Future<List<ReviewSchedule>> getAllReviewSchedules() async {
    return _reviewSchedules.values.toList();
  }

  Future<ReviewSchedule?> getReviewSchedule(String questionId) async {
    return _reviewSchedules[questionId];
  }

  // Placement Test
  Future<void> markPlacementTestComplete() async {
    _placementTestCompleted = true;
  }

  Future<bool> isPlacementTestCompleted() async {
    return _placementTestCompleted;
  }

  // Stats
  Future<Map<String, dynamic>> getStats() async {
    final total = _attempts.length;
    final correct = _attempts.where((a) => a.isCorrect).length;
    final accuracy = total > 0 ? (correct / total * 100) : 0;

    return {
      'total_attempts': total,
      'correct_attempts': correct,
      'accuracy': accuracy,
      'current_level': _skillRating.level,
    };
  }

  // En çok yanlış yapılan sorular
  Future<List<String>> getMostFailedQuestionIds({int limit = 20}) async {
    final failCounts = <String, int>{};
    
    for (final attempt in _attempts) {
      if (!attempt.isCorrect) {
        failCounts[attempt.questionId] = (failCounts[attempt.questionId] ?? 0) + 1;
      }
    }

    final sorted = failCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(limit).map((e) => e.key).toList();
  }

  // Reset (test için)
  Future<void> clearAllData() async {
    _attempts.clear();
    _reviewSchedules.clear();
    _skillRating = SkillRating.initial();
    _placementTestCompleted = false;
  }
}
