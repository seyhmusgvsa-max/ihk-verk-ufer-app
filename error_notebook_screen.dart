import 'package:flutter/material.dart';
import '../services/question_service.dart';
import '../services/data_service.dart';
import '../models/question.dart';
import 'question_session_screen.dart';

class ErrorNotebookScreen extends StatefulWidget {
  const ErrorNotebookScreen({Key? key}) : super(key: key);

  @override
  State<ErrorNotebookScreen> createState() => _ErrorNotebookScreenState();
}

class _ErrorNotebookScreenState extends State<ErrorNotebookScreen> {
  final _questionService = QuestionService();
  final _dataService = DataService();

  List<Question> _errorQuestions = [];
  bool _isLoading = true;
  String _selectedTag = 'Tümü';

  @override
  void initState() {
    super.initState();
    _loadErrorQuestions();
  }

  Future<void> _loadErrorQuestions() async {
    await _questionService.loadQuestions();
    final failedIds = await _dataService.getMostFailedQuestionIds(limit: 50);
    
    final questions = _questionService
        .getAllQuestions()
        .where((q) => failedIds.contains(q.id))
        .toList();

    // Sort by fail count
    questions.sort((a, b) {
      final aIndex = failedIds.indexOf(a.id);
      final bIndex = failedIds.indexOf(b.id);
      return aIndex.compareTo(bIndex);
    });

    setState(() {
      _errorQuestions = questions;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hata Defteri')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorQuestions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Hata Defteri'),
          backgroundColor: Colors.red,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 80, color: Colors.green),
              SizedBox(height: 20),
              Text(
                'Henüz hata yok!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text('Daha fazla soru çözdükçe burası dolacak.'),
            ],
          ),
        ),
      );
    }

    final tags = _getAllTags();
    final filteredQuestions = _selectedTag == 'Tümü'
        ? _errorQuestions
        : _errorQuestions.where((q) => q.tags.contains(_selectedTag)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hata Defteri'),
        backgroundColor: Colors.red,
      ),
      body: Column(
        children: [
          // Tag Filter
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: tags.length,
              itemBuilder: (context, index) {
                final tag = tags[index];
                final isSelected = tag == _selectedTag;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(tag),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedTag = tag);
                    },
                    backgroundColor: Colors.grey[200],
                    selectedColor: Colors.red[100],
                    checkmarkColor: Colors.red,
                  ),
                );
              },
            ),
          ),

          // Question Count
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${filteredQuestions.length} yanlış soru',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),

          // Question List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredQuestions.length,
              itemBuilder: (context, index) {
                final question = filteredQuestions[index];
                return _buildQuestionCard(question, index);
              },
            ),
          ),

          // Practice Button
          if (filteredQuestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () => _startPractice(filteredQuestions),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Bu Soruları Tekrar Çöz',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Question question, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red,
          child: Text(
            '${index + 1}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          question.text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 6,
            children: question.tags
                .map((tag) => Chip(
                      label: Text(tag, style: const TextStyle(fontSize: 10)),
                      backgroundColor: Colors.red[100],
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ))
                .toList(),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Doğru Cevap:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...question.correctAnswers.map((index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.check, color: Colors.green, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(question.options[index]),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Açıklama:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  question.explanation,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getAllTags() {
    final tags = <String>{'Tümü'};
    for (final question in _errorQuestions) {
      tags.addAll(question.tags);
    }
    return tags.toList();
  }

  Future<void> _startPractice(List<Question> questions) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionSessionScreen(questions: questions),
      ),
    );
    _loadErrorQuestions();
  }
}
