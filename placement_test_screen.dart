import 'package:flutter/material.dart';
import 'dart:async';
import '../models/question.dart';
import '../models/attempt.dart';
import '../services/question_service.dart';
import '../services/level_engine.dart';
import '../services/review_engine.dart';
import '../services/data_service.dart';
import 'placement_result_screen.dart';

class PlacementTestScreen extends StatefulWidget {
  const PlacementTestScreen({Key? key}) : super(key: key);

  @override
  State<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends State<PlacementTestScreen> {
  final _questionService = QuestionService();
  final _levelEngine = LevelEngine();
  final _reviewEngine = ReviewEngine();
  final _dataService = DataService();

  List<Question> _questions = [];
  int _currentIndex = 0;
  List<Attempt> _attempts = [];
  DateTime? _questionStartTime;
  
  Set<int> _selectedAnswers = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    await _questionService.loadQuestions();
    final questions = _questionService.getPlacementTestQuestions();
    
    setState(() {
      _questions = questions;
      _isLoading = false;
      _questionStartTime = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Seviye Testi')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Soru ${_currentIndex + 1}/${_questions.length}'),
        backgroundColor: Colors.orange,
      ),
      body: Column(
        children: [
          // Progress Bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
            minHeight: 8,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tags
                          Wrap(
                            spacing: 8,
                            children: question.tags
                                .map((tag) => Chip(
                                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                                      backgroundColor: Colors.blue[100],
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 15),
                          
                          // Question Text
                          Text(
                            question.text,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Options
                  ...List.generate(question.options.length, (index) {
                    final isSelected = _selectedAnswers.contains(index);
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _handleAnswerTap(index, question.type),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.orange[100] : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? Colors.orange : Colors.grey[300]!,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                question.type == QuestionType.multiChoice
                                    ? (isSelected ? Icons.check_box : Icons.check_box_outline_blank)
                                    : (isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                                color: isSelected ? Colors.orange : Colors.grey,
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
                ],
              ),
            ),
          ),

          // Submit Button
          Container(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: _selectedAnswers.isEmpty ? null : _submitAnswer,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _currentIndex < _questions.length - 1 ? 'Devam' : 'Bitir',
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
    final question = _questions[_currentIndex];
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
    _attempts.add(attempt);

    // Update rating
    final currentRating = await _dataService.getSkillRating();
    final newRating = _levelEngine.updateRating(currentRating, question, isCorrect, timeMs);
    await _dataService.saveSkillRating(newRating);

    // Create review schedule
    final schedule = _reviewEngine.createInitialSchedule(question.id, isCorrect);
    await _dataService.saveReviewSchedule(schedule);

    // Show feedback briefly
    await _showFeedbackDialog(isCorrect, question.explanation);

    // Next question or finish
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswers.clear();
        _questionStartTime = DateTime.now();
      });
    } else {
      await _finishTest();
    }
  }

  Future<void> _showFeedbackDialog(bool isCorrect, String explanation) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: isCorrect ? Colors.green : Colors.red,
              size: 30,
            ),
            const SizedBox(width: 10),
            Text(isCorrect ? 'Doğru!' : 'Yanlış'),
          ],
        ),
        content: Text(explanation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Devam'),
          ),
        ],
      ),
    );
  }

  Future<void> _finishTest() async {
    // Analyze results
    final result = _levelEngine.analyzePlacementTest(_attempts, _questions);
    
    // Mark test as complete
    await _dataService.markPlacementTestComplete();

    // Navigate to result screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PlacementResultScreen(result: result),
      ),
    );
  }
}
