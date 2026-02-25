class ReviewSchedule {
  final String questionId;
  final ReviewBucket bucket;
  final DateTime nextReviewAt;
  final int intervalDays;

  ReviewSchedule({
    required this.questionId,
    required this.bucket,
    required this.nextReviewAt,
    required this.intervalDays,
  });

  factory ReviewSchedule.fromJson(Map<String, dynamic> json) {
    return ReviewSchedule(
      questionId: json['question_id'],
      bucket: ReviewBucket.values.firstWhere(
        (e) => e.toString().split('.').last == json['bucket'],
      ),
      nextReviewAt: DateTime.parse(json['next_review_at']),
      intervalDays: json['interval_days'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'bucket': bucket.toString().split('.').last,
      'next_review_at': nextReviewAt.toIso8601String(),
      'interval_days': intervalDays,
    };
  }

  ReviewSchedule copyWith({
    ReviewBucket? bucket,
    DateTime? nextReviewAt,
    int? intervalDays,
  }) {
    return ReviewSchedule(
      questionId: questionId,
      bucket: bucket ?? this.bucket,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      intervalDays: intervalDays ?? this.intervalDays,
    );
  }

  static ReviewSchedule initial(String questionId) {
    return ReviewSchedule(
      questionId: questionId,
      bucket: ReviewBucket.medium,
      nextReviewAt: DateTime.now().add(Duration(days: 3)),
      intervalDays: 3,
    );
  }
}

enum ReviewBucket {
  weak,    // Zayıf: 1 → 3 → 7 gün
  medium,  // Orta: 3 → 7 → 14 gün
  strong,  // Güçlü: 7 → 14 → 30 gün
}
