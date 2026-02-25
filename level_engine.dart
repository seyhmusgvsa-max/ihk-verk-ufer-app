import '../models/question.dart';
import '../models/attempt.dart';
import '../models/skill_rating.dart';

class LevelEngine {
  static final LevelEngine _instance = LevelEngine._internal();
  factory LevelEngine() => _instance;
  LevelEngine._internal();

  // ELO-benzeri rating güncelleme
  SkillRating updateRating(
    SkillRating currentRating,
    Question question,
    bool isCorrect,
    int timeMs,
  ) {
    final double K = 32.0; // Öğrenme hızı faktörü
    final expectedScore = _calculateExpectedScore(
      currentRating.overallRating,
      question.difficulty.toDouble(),
    );
    
    final actualScore = isCorrect ? 1.0 : 0.0;
    
    // Hız bonusu/cezası
    final speedFactor = _calculateSpeedFactor(timeMs, question.difficulty);
    
    // Yeni rating
    final delta = K * (actualScore - expectedScore) * speedFactor;
    final newOverallRating = (currentRating.overallRating + delta).clamp(1.0, 10.0);
    
    // Konu bazlı rating güncelle
    final newRatingByTag = Map<String, double>.from(currentRating.ratingByTag);
    for (final tag in question.tags) {
      final currentTagRating = newRatingByTag[tag] ?? 5.0;
      final tagDelta = K * (actualScore - expectedScore) * speedFactor * 0.8;
      newRatingByTag[tag] = (currentTagRating + tagDelta).clamp(1.0, 10.0);
    }
    
    return currentRating.copyWith(
      overallRating: newOverallRating,
      ratingByTag: newRatingByTag,
      updatedAt: DateTime.now(),
    );
  }

  // Beklenen başarı oranı (ELO formülü)
  double _calculateExpectedScore(double playerRating, double questionDifficulty) {
    // Zorluk 1-5 → 2-8 rating'e çevir
    final adjustedDifficulty = 2.0 + (questionDifficulty - 1) * 1.5;
    final diff = adjustedDifficulty - playerRating;
    return 1.0 / (1.0 + math.pow(10, diff / 4));
  }

  // Hız faktörü: hızlı cevap = bonus, yavaş = ceza
  double _calculateSpeedFactor(int timeMs, int difficulty) {
    // Beklenen süre: zorlukla artar
    final expectedSeconds = 15 + (difficulty * 10);
    final actualSeconds = timeMs / 1000;
    
    if (actualSeconds < expectedSeconds * 0.5) {
      return 1.2; // Çok hızlı
    } else if (actualSeconds < expectedSeconds) {
      return 1.0; // Normal
    } else if (actualSeconds < expectedSeconds * 2) {
      return 0.8; // Yavaş
    } else {
      return 0.6; // Çok yavaş
    }
  }

  // Seviye tespit analizi
  PlacementTestResult analyzePlacementTest(List<Attempt> attempts, List<Question> questions) {
    if (attempts.isEmpty) {
      return PlacementTestResult(
        overallLevel: 5,
        overallRating: 5.0,
        tagRatings: {},
        weakTopics: [],
        strongTopics: [],
      );
    }

    // Genel performans
    final correctCount = attempts.where((a) => a.isCorrect).length;
    final accuracy = correctCount / attempts.length;
    
    // Zorluk bazlı analiz
    final questionMap = {for (var q in questions) q.id: q};
    double totalWeightedScore = 0;
    double totalWeight = 0;
    
    for (final attempt in attempts) {
      final question = questionMap[attempt.questionId];
      if (question == null) continue;
      
      final weight = question.difficulty.toDouble();
      totalWeight += weight;
      if (attempt.isCorrect) {
        totalWeightedScore += weight;
      }
    }
    
    final weightedAccuracy = totalWeight > 0 ? totalWeightedScore / totalWeight : 0.5;
    final overallRating = 1.0 + (weightedAccuracy * 9.0);
    
    // Konu bazlı analiz
    final tagStats = <String, _TagStats>{};
    for (final attempt in attempts) {
      final question = questionMap[attempt.questionId];
      if (question == null) continue;
      
      for (final tag in question.tags) {
        tagStats[tag] ??= _TagStats();
        tagStats[tag]!.total++;
        if (attempt.isCorrect) {
          tagStats[tag]!.correct++;
        }
        tagStats[tag]!.totalDifficulty += question.difficulty;
      }
    }
    
    final tagRatings = <String, double>{};
    for (final entry in tagStats.entries) {
      final stat = entry.value;
      final accuracy = stat.correct / stat.total;
      final avgDifficulty = stat.totalDifficulty / stat.total;
      tagRatings[entry.key] = 1.0 + (accuracy * 9.0) * (avgDifficulty / 3.0);
    }
    
    // Zayıf ve güçlü konular
    final sortedTags = tagRatings.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    
    final weakTopics = sortedTags
        .where((e) => e.value < 5.0)
        .take(3)
        .map((e) => e.key)
        .toList();
    
    final strongTopics = sortedTags
        .reversed
        .where((e) => e.value >= 7.0)
        .take(3)
        .map((e) => e.key)
        .toList();
    
    return PlacementTestResult(
      overallLevel: overallRating.clamp(1.0, 10.0).toInt(),
      overallRating: overallRating.clamp(1.0, 10.0),
      tagRatings: tagRatings,
      weakTopics: weakTopics,
      strongTopics: strongTopics,
    );
  }
}

class _TagStats {
  int total = 0;
  int correct = 0;
  int totalDifficulty = 0;
}

class PlacementTestResult {
  final int overallLevel;
  final double overallRating;
  final Map<String, double> tagRatings;
  final List<String> weakTopics;
  final List<String> strongTopics;

  PlacementTestResult({
    required this.overallLevel,
    required this.overallRating,
    required this.tagRatings,
    required this.weakTopics,
    required this.strongTopics,
  });
}

// Math import için
import 'dart:math' as math;
