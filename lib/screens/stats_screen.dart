import 'dart:math';

import 'package:flutter/material.dart';
import '../logic/stats_service.dart';
import '../widgets/ad_banner.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  GameStats? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await StatsService.load();
    if (mounted) setState(() => _stats = stats);
  }

  Future<void> _onResetPressed() async {
    final confirmed = await _showMathConfirmDialog();
    if (confirmed == true) {
      await StatsService.reset();
      await _loadStats();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stats have been reset.')),
        );
      }
    }
  }

  /// Asks a simple addition question; returns true only on a correct answer.
  Future<bool?> _showMathConfirmDialog() {
    final random = Random();
    final a = random.nextInt(8) + 2; // 2-9
    final b = random.nextInt(8) + 2; // 2-9
    final controller = TextEditingController();
    String? errorText;

    return showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Reset stats?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'This permanently erases all your stats. '
                'To confirm, solve:',
              ),
              const SizedBox(height: 12),
              Text(
                '$a + $b = ?',
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold),
              ),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'Answer',
                  errorText: errorText,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (int.tryParse(controller.text.trim()) == a + b) {
                  Navigator.pop(context, true);
                } else {
                  setDialogState(() => errorText = 'Wrong answer, try again');
                }
              },
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(IconData icon, String label, String value) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(label),
        trailing: Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    return Scaffold(
      appBar: AppBar(title: const Text('My Stats')),
      body: Column(
        children: [
          const AdBanner(),
          Expanded(
            child: stats == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _statCard(
                        Icons.check_circle_outline,
                        'Completed puzzles',
                        stats.completed.toString(),
                      ),
                      _statCard(
                        Icons.timer_outlined,
                        'Average time',
                        stats.formattedAverageTime,
                      ),
                      _statCard(
                        Icons.close,
                        'Average incorrect',
                        stats.completed == 0
                            ? '--'
                            : stats.averageMistakes.toStringAsFixed(1),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.public, size: 32),
                                  SizedBox(width: 12),
                                  Text(
                                    'Global rankings',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Coming soon! Compete with players around '
                                'the world once online leaderboards launch.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: _onResetPressed,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Reset stats'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
