import 'package:flutter/material.dart';
import '../services/data_service.dart';
import 'placement_test_screen.dart';
import 'training_screen.dart';
import 'error_notebook_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _dataService = DataService();
  bool _isPlacementDone = false;
  int _currentLevel = 5;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final placementDone = await _dataService.isPlacementTestCompleted();
    final rating = await _dataService.getSkillRating();
    final stats = await _dataService.getStats();
    
    setState(() {
      _isPlacementDone = placementDone;
      _currentLevel = rating.level;
      _stats = stats;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IHK Verkäufer Prüfung'),
        centerTitle: true,
        backgroundColor: Colors.blue[700],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Stats Card
              _buildStatsCard(),
              const SizedBox(height: 30),

              // Main Buttons
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_isPlacementDone) ...[
                      _buildMainButton(
                        icon: Icons.assessment,
                        title: 'Seviye Testi',
                        subtitle: 'Senin seviyeni belirle (20 soru)',
                        color: Colors.orange,
                        onTap: () => _navigateToPlacementTest(),
                      ),
                      const SizedBox(height: 20),
                    ],
                    
                    _buildMainButton(
                      icon: Icons.fitness_center,
                      title: 'Antrenman',
                      subtitle: _isPlacementDone 
                          ? 'Zayıf konuları çalış'
                          : 'Serbest çalışma',
                      color: Colors.green,
                      onTap: _isPlacementDone 
                          ? () => _navigateToTraining()
                          : null,
                      disabled: !_isPlacementDone,
                    ),
                    const SizedBox(height: 20),
                    
                    _buildMainButton(
                      icon: Icons.book,
                      title: 'Hata Defteri',
                      subtitle: 'En çok yanlış yaptığın sorular',
                      color: Colors.red,
                      onTap: _isPlacementDone
                          ? () => _navigateToErrorNotebook()
                          : null,
                      disabled: !_isPlacementDone,
                    ),
                  ],
                ),
              ),

              // Debug Reset Button (sadece development)
              TextButton(
                onPressed: () async {
                  await _dataService.clearAllData();
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tüm veriler sıfırlandı')),
                  );
                },
                child: const Text('Reset (Dev Only)', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue[200]!, width: 2),
      ),
      child: Column(
        children: [
          Text(
            _isPlacementDone ? 'Level $_currentLevel' : 'Seviye Bilinmiyor',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          const SizedBox(height: 10),
          if (_stats.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Sorular', _stats['total_attempts'].toString()),
                _buildStatItem('Doğruluk', '${_stats['accuracy'].toStringAsFixed(0)}%'),
              ],
            ),
          ] else ...[
            const Text('Henüz veri yok', style: TextStyle(color: Colors.grey)),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildMainButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback? onTap,
    bool disabled = false,
  }) {
    return Opacity(
      opacity: disabled ? 0.5 : 1.0,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 3),
          ),
          child: Row(
            children: [
              Icon(icon, size: 50, color: color),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              if (!disabled)
                Icon(Icons.arrow_forward_ios, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _navigateToPlacementTest() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlacementTestScreen()),
    );
    _loadData();
  }

  Future<void> _navigateToTraining() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TrainingScreen()),
    );
    _loadData();
  }

  Future<void> _navigateToErrorNotebook() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ErrorNotebookScreen()),
    );
    _loadData();
  }
}
