import '../models/review_schedule.dart';
import '../models/attempt.dart';
import '../models/question.dart';

class ReviewEngine {
  static final ReviewEngine _instance = ReviewEngine._internal();
  factory ReviewEngine() => _instance;
  ReviewEngine._internal();

  // Tekrar zamanlaması güncelle
  ReviewSchedule updateSchedule(
    ReviewSchedule currentSchedule,
    bool isCorrect,
    int timeMs,
  ) {
    final currentBucket = currentSchedule.bucket;
    ReviewBucket newBucket;
    int newInterval;

    if (isCorrect) {
      final isFast = timeMs < 30000; // 30 saniyeden hızlı

      if (currentBucket == ReviewBucket.weak) {
        newBucket = isFast ? ReviewBucket.medium : ReviewBucket.weak;
        newInterval = isFast ? 3 : 1;
      } else if (currentBucket == ReviewBucket.medium) {
        newBucket = isFast ? ReviewBucket.strong : ReviewBucket.medium;
        newInterval = isFast ? 7 : 3;
      } else {
        // strong
        newBucket = ReviewBucket.strong;
        newInterval = _getNextStrongInterval(currentSchedule.intervalDays);
      }
    } else {
      // Yanlış cevap → weak'e düş
      newBucket = ReviewBucket.weak;
      newInterval = 1;
    }

    return currentSchedule.copyWith(
      bucket: newBucket,
      intervalDays: newInterval,
      nextReviewAt: DateTime.now().add(Duration(days: newInterval)),
    );
  }

  int _getNextStrongInterval(int currentInterval) {
    if (currentInterval <= 7) return 14;
    if (currentInterval <= 14) return 30;
    return 30; // Max 30 gün
  }

  // Bugün tekrar edilecek soruları al
  List<String> getDueQuestionIds(
    List<ReviewSchedule> allSchedules,
    DateTime now,
  ) {
    return allSchedules
        .where((s) => s.nextReviewAt.isBefore(now) || s.nextReviewAt.isAtSameMomentAs(now))
        .map((s) => s.questionId)
        .toList();
  }

  // Zayıf soruları al
  List<String> getWeakQuestionIds(List<ReviewSchedule> allSchedules) {
    return allSchedules
        .where((s) => s.bucket == ReviewBucket.weak)
        .map((s) => s.questionId)
        .toList();
  }

  // Performans analizi
  ReviewStats getStats(List<ReviewSchedule> allSchedules) {
    final weak = allSchedules.where((s) => s.bucket == ReviewBucket.weak).length;
    final medium = allSchedules.where((s) => s.bucket == ReviewBucket.medium).length;
    final strong = allSchedules.where((s) => s.bucket == ReviewBucket.strong).length;

    return ReviewStats(
      weakCount: weak,
      mediumCount: medium,
      strongCount: strong,
      totalCount: allSchedules.length,
    );
  }

  // Soru için ilk schedule oluştur
  ReviewSchedule createInitialSchedule(String questionId, bool? firstAttemptCorrect) {
    if (firstAttemptCorrect == true) {
      return ReviewSchedule(
        questionId: questionId,
        bucket: ReviewBucket.medium,
        nextReviewAt: DateTime.now().add(Duration(days: 3)),
        intervalDays: 3,
      );
    } else {
      return ReviewSchedule(
        questionId: questionId,
        bucket: ReviewBucket.weak,
        nextReviewAt: DateTime.now().add(Duration(days: 1)),
        intervalDays: 1,
      );
    }
  }
}

class ReviewStats {
  final int weakCount;
  final int mediumCount;
  final int strongCount;
  final int totalCount;

  ReviewStats({
    required this.weakCount,
    required this.mediumCount,
    required this.strongCount,
    required this.totalCount,
  });

  double get weakPercentage => totalCount > 0 ? (weakCount / totalCount) * 100 : 0;
  double get mediumPercentage => totalCount > 0 ? (mediumCount / totalCount) * 100 : 0;
  double get strongPercentage => totalCount > 0 ? (strongCount / totalCount) * 100 : 0;
}
