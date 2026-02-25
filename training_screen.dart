import 'package:flutter/material.dart';
import '../services/question_service.dart';
import '../services/review_engine.dart';
import '../services/data_service.dart';
import '../models/question.dart';
import 'question_session_screen.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({Key? key}) : super(key: key);

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  final _questionService = QuestionService();
  final _reviewEngine = ReviewEngine();
  final _dataService = DataService();

  int _weakCount = 0;
  int _dueCount = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final schedules = await _dataService.getAllReviewSchedules();
    final stats = _reviewEngine.getStats(schedules);
    final dueIds = _reviewEngine.getDueQuestionIds(schedules, DateTime.now());

    setState(() {
      _weakCount = stats.weakCount;
      _dueCount = dueIds.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrenman'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Ne Çalışmak İstersin?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            _buildTrainingOption(
              icon: Icons.priority_high,
              title: 'Zayıf Sorular',
              subtitle: '$_weakCount soru seni bekliyor',
              color: Colors.red,
              onTap: () => _startSession(SessionType.weak),
            ),

            const SizedBox(height: 15),

            _buildTrainingOption(
              icon: Icons.alarm,
              title: 'Bugün Tekrar',
              subtitle: '$_dueCount soru zamanı geldi',
              color: Colors.orange,
              onTap: () => _startSession(SessionType.due),
            ),

            const SizedBox(height: 15),

            _buildTrainingOption(
              icon: Icons.shuffle,
              title: 'Karışık Sorular',
              subtitle: 'Rastgele 20 soru',
              color: Colors.blue,
              onTap: () => _startSession(SessionType.random),
            ),

            const SizedBox(height: 15),

            _buildTrainingOption(
              icon: Icons.category,
              title: 'Konu Seç',
              subtitle: 'Belirli bir konuyu çalış',
              color: Colors.purple,
              onTap: () => _showTopicPicker(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color),
          ],
        ),
      ),
    );
  }

  Future<void> _startSession(SessionType type) async {
    await _questionService.loadQuestions();
    final schedules = await _dataService.getAllReviewSchedules();
    
    List<Question> questions;

    switch (type) {
      case SessionType.weak:
        final weakIds = _reviewEngine.getWeakQuestionIds(schedules);
        if (weakIds.isEmpty) {
          _showNoQuestionsDialog('Zayıf sorun yok—harikasın!');
          return;
        }
        questions = _questionService.getAllQuestions()
            .where((q) => weakIds.contains(q.id))
            .toList();
        break;

      case SessionType.due:
        final dueIds = _reviewEngine.getDueQuestionIds(schedules, DateTime.now());
        if (dueIds.isEmpty) {
          _showNoQuestionsDialog('Bugün tekrar edilecek soru yok.');
          return;
        }
        questions = _questionService.getAllQuestions()
            .where((q) => dueIds.contains(q.id))
            .toList();
        break;

      case SessionType.random:
        questions = _questionService.getRandomQuestions(20);
        break;

      case SessionType.topic:
        return; // Handled by topic picker
    }

    if (questions.isEmpty) {
      _showNoQuestionsDialog('Soru bulunamadı.');
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionSessionScreen(questions: questions),
      ),
    );

    _loadStats();
  }

  void _showNoQuestionsDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bilgi'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Future<void> _showTopicPicker() async {
    await _questionService.loadQuestions();
    final tags = _questionService.getAllTags();

    final selectedTag = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konu Seç'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: tags.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(tags[index]),
                onTap: () => Navigator.pop(context, tags[index]),
              );
            },
          ),
        ),
      ),
    );

    if (selectedTag != null) {
      final questions = _questionService.getQuestionsByTag(selectedTag);
      if (questions.isEmpty) {
        _showNoQuestionsDialog('Bu konuda soru yok.');
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuestionSessionScreen(questions: questions),
        ),
      );

      _loadStats();
    }
  }
}

enum SessionType { weak, due, random, topic }
