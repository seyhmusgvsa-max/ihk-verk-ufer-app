class Attempt {
  final String id;
  final String questionId;
  final bool isCorrect;
  final int timeMs;
  final DateTime timestamp;
  final ConfidenceLevel? confidence;

  Attempt({
    required this.id,
    required this.questionId,
    required this.isCorrect,
    required this.timeMs,
    required this.timestamp,
    this.confidence,
  });

  factory Attempt.fromJson(Map<String, dynamic> json) {
    return Attempt(
      id: json['id'],
      questionId: json['question_id'],
      isCorrect: json['is_correct'],
      timeMs: json['time_ms'],
      timestamp: DateTime.parse(json['timestamp']),
      confidence: json['confidence'] != null
          ? ConfidenceLevel.values.firstWhere(
              (e) => e.toString().split('.').last == json['confidence'],
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_id': questionId,
      'is_correct': isCorrect,
      'time_ms': timeMs,
      'timestamp': timestamp.toIso8601String(),
      'confidence': confidence?.toString().split('.').last,
    };
  }
}

enum ConfidenceLevel {
  sure,     // Eminim
  unsure,   // Emin değilim
}
