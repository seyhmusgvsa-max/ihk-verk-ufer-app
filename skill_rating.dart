class SkillRating {
  final double overallRating; // 1-10 arası
  final Map<String, double> ratingByTag; // Konu bazlı: {'Verkauf': 7.2, 'Warenkunde': 5.5}
  final DateTime updatedAt;

  SkillRating({
    required this.overallRating,
    required this.ratingByTag,
    required this.updatedAt,
  });

  factory SkillRating.initial() {
    return SkillRating(
      overallRating: 5.0,
      ratingByTag: {},
      updatedAt: DateTime.now(),
    );
  }

  factory SkillRating.fromJson(Map<String, dynamic> json) {
    return SkillRating(
      overallRating: json['overall_rating'].toDouble(),
      ratingByTag: Map<String, double>.from(json['rating_by_tag']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'overall_rating': overallRating,
      'rating_by_tag': ratingByTag,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  SkillRating copyWith({
    double? overallRating,
    Map<String, double>? ratingByTag,
    DateTime? updatedAt,
  }) {
    return SkillRating(
      overallRating: overallRating ?? this.overallRating,
      ratingByTag: ratingByTag ?? this.ratingByTag,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get level => (overallRating).clamp(1, 10).toInt();
}
