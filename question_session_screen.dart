import 'package:flutter/material.dart';
import 'dart:async';
import '../models/question.dart';
import '../models/attempt.dart';
import '../services/level_engine.dart';
import '../services/review_engine.dart';
import '../services/data_service.dart';

class QuestionSessionScreen extends StatefulWidget {
  final List<Question> questions;

  const QuestionSessionScreen({Key? key, required this.questions}) : super(key: key);

  @override
  State<QuestionSessionScreen> createState() => _QuestionSessionScreenState();
}

class _QuestionSessionScreenState extends State<QuestionSessionScreen> {
  final _levelEngine = LevelEngine();
  final _reviewEngine = ReviewEngine();
  final _dataService = DataService();

  int _currentIndex = 0;
  Set<int> _selectedAnswers = {};
  DateTime? _questionStartTime;
  bool _showingFeedback = false;
  bool _isCorrect = false;

  int _correctCount = 0;
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _questionStartTime = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentIndex];
    final progress = (_currentIndex + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Soru ${_currentIndex + 1}/${widget.questions.length}'),
        backgroundColor: Colors.green,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: Text(
                '$_correctCount / $_totalCount',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            minHeight: 8,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question Card
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            children: question.tags
                                .map((tag) => Chip(
                                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                                      backgroundColor: Colors.green[100],
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            question.text,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Options
                  ...List.generate(question.options.length, (index) {
                    final isSelected = _selectedAnswers.contains(index);
                    Color? backgroundColor;
                    Color? borderColor;

                    if (_showingFeedback) {
                      if (question.correctAnswers.contains(index)) {
                        backgroundColor = Colors.green[100];
                        borderColor = Colors.green;
                      } else if (isSelected) {
                        backgroundColor = Colors.red[100];
                        borderColor = Colors.red;
                      }
                    } else {
                      backgroundColor = isSelected ? Colors.green[100] : Colors.grey[100];
                      borderColor = isSelected ? Colors.green : Colors.grey[300];
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: _showingFeedback ? null : () => _handleAnswerTap(index, question.type),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderColor!, width: 2),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                question.type == QuestionType.multiChoice
                                    ? (isSelected ? Icons.check_box : Icons.check_box_outline_blank)
                                    : (isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                                color: _showingFeedback
                                    ? (question.correctAnswers.contains(index)
                                        ? Colors.green
                                        : (isSelected ? Colors.red : Colors.grey))
                                    : (isSelected ? Colors.green : Colors.grey),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  question.options[index],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  // Feedback
                  if (_showingFeedback) ...[
                    const SizedBox(height: 20),
                    Card(
                      color: _isCorrect ? Colors.green[50] : Colors.red[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _isCorrect ? Icons.check_circle : Icons.cancel,
                                  color: _isCorrect ? Colors.green : Colors.red,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _isCorrect ? 'Doğru!' : 'Yanlış',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: _isCorrect ? Colors.green : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              question.explanation,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Button
          Container(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: _showingFeedback
                  ? _nextQuestion
                  : (_selectedAnswers.isEmpty ? null : _submitAnswer),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _showingFeedback
                    ? (_currentIndex < widget.questions.length - 1 ? 'Devam' : 'Bitir')
                    : 'Kontrol Et',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleAnswerTap(int index, QuestionType type) {
    setState(() {
      if (type == QuestionType.multiChoice) {
        if (_selectedAnswers.contains(index)) {
          _selectedAnswers.remove(index);
        } else {
          _selectedAnswers.add(index);
        }
      } else {
        _selectedAnswers = {index};
      }
    });
  }

  Future<void> _submitAnswer() async {
    final question = widget.questions[_currentIndex];
    final timeMs = DateTime.now().difference(_questionStartTime!).inMilliseconds;
    final userAnswers = _selectedAnswers.toList()..sort();
    final isCorrect = question.isCorrect(userAnswers);

    // Save attempt
    final attempt = Attempt(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      questionId: question.id,
      isCorrect: isCorrect,
      timeMs: timeMs,
      timestamp: DateTime.now(),
    );
    await _dataService.saveAttempt(attempt);

    // Update rating
    final currentRating = await _dataService.getSkillRating();
    final newRating = _levelEngine.updateRating(currentRating, question, isCorrect, timeMs);
    await _dataService.saveSkillRating(newRating);

    // Update review schedule
    final existingSchedule = await _dataService.getReviewSchedule(question.id);
    final schedule = existingSchedule ?? _reviewEngine.createInitialSchedule(question.id, isCorrect);
    final newSchedule = _reviewEngine.updateSchedule(schedule, isCorrect, timeMs);
    await _dataService.saveReviewSchedule(newSchedule);

    // Update stats
    _totalCount++;
    if (isCorrect) _correctCount++;

    setState(() {
      _showingFeedback = true;
      _isCorrect = isCorrect;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswers.clear();
        _showingFeedback = false;
        _questionStartTime = DateTime.now();
      });
    } else {
      _finishSession();
    }
  }

  void _finishSession() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Oturum Tamamlandı!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$_correctCount / $_totalCount',
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Doğruluk: ${(_correctCount / _totalCount * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close session screen
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}
