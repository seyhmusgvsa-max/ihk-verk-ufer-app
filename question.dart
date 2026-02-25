class Question {
  final String id;
  final String text;
  final List<String> options;
  final List<int> correctAnswers; // Multi-select için
  final String explanation;
  final List<String> tags; // ['Verkauf', 'Warenkunde', vb.]
  final int difficulty; // 1-5
  final QuestionType type;
  final String? trapTag; // "yüzde hesap hatası" gibi

  Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswers,
    required this.explanation,
    required this.tags,
    required this.difficulty,
    required this.type,
    this.trapTag,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      text: json['text'],
      options: List<String>.from(json['options']),
      correctAnswers: List<int>.from(json['correct_answers']),
      explanation: json['explanation'],
      tags: List<String>.from(json['tags']),
      difficulty: json['difficulty'],
      type: QuestionType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      trapTag: json['trap_tag'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'options': options,
      'correct_answers': correctAnswers,
      'explanation': explanation,
      'tags': tags,
      'difficulty': difficulty,
      'type': type.toString().split('.').last,
      'trap_tag': trapTag,
    };
  }

  bool isCorrect(List<int> userAnswers) {
    if (userAnswers.length != correctAnswers.length) return false;
    final sortedUser = List<int>.from(userAnswers)..sort();
    final sortedCorrect = List<int>.from(correctAnswers)..sort();
    for (int i = 0; i < sortedUser.length; i++) {
      if (sortedUser[i] != sortedCorrect[i]) return false;
    }
    return true;
  }
}

enum QuestionType {
  singleChoice, // Tek doğru
  multiChoice,  // Çoklu doğru
  trueFalse,    // Doğru/Yanlış
}
