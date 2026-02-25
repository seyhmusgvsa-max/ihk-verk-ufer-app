import 'package:flutter/material.dart';
import '../services/level_engine.dart';

class PlacementResultScreen extends StatelessWidget {
  final PlacementTestResult result;

  const PlacementResultScreen({Key? key, required this.result}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seviye Testi Sonucu'),
        backgroundColor: Colors.orange,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Overall Level
            Card(
              elevation: 4,
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  children: [
                    const Text(
                      'Senin Seviyen',
                      style: TextStyle(fontSize: 20, color: Colors.grey),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Level ${result.overallLevel}',
                      style: TextStyle(
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[900],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _getLevelDescription(result.overallLevel),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Topic Breakdown
            const Text(
              'Konu Bazlı Performans',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            ...result.tagRatings.entries.map((entry) {
              final rating = entry.value;
              final level = rating.clamp(1.0, 10.0).toInt();
              final color = _getRatingColor(rating);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Level $level',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    LinearProgressIndicator(
                      value: rating / 10.0,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 10,
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 30),

            // Weak Topics
            if (result.weakTopics.isNotEmpty) ...[
              const Text(
                '🎯 Odaklanman Gereken Konular',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...result.weakTopics.map((topic) => Card(
                    color: Colors.red[50],
                    child: ListTile(
                      leading: const Icon(Icons.warning, color: Colors.red),
                      title: Text(topic),
                      subtitle: const Text('Bu konuyu daha çok çalışmalısın'),
                    ),
                  )),
              const SizedBox(height: 20),
            ],

            // Strong Topics
            if (result.strongTopics.isNotEmpty) ...[
              const Text(
                '💪 Güçlü Olduğun Konular',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...result.strongTopics.map((topic) => Card(
                    color: Colors.green[50],
                    child: ListTile(
                      leading: const Icon(Icons.check_circle, color: Colors.green),
                      title: Text(topic),
                      subtitle: const Text('Harika gidiyorsun!'),
                    ),
                  )),
              const SizedBox(height: 20),
            ],

            // Action Button
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Antrenmana Başla',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getLevelDescription(int level) {
    if (level <= 3) return 'Başlangıç seviyesi—çok çalışman gerekiyor!';
    if (level <= 5) return 'Orta seviye—yolun yarısındasın.';
    if (level <= 7) return 'İyi seviye—sınava hazırsın gibi.';
    if (level <= 9) return 'Harika seviye—çok iyisin!';
    return 'Mükemmel—sen bu işi biliyorsun!';
  }

  Color _getRatingColor(double rating) {
    if (rating < 4.0) return Colors.red;
    if (rating < 6.0) return Colors.orange;
    if (rating < 8.0) return Colors.blue;
    return Colors.green;
  }
}
