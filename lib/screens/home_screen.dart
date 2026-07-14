import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_screen.dart';
import 'stats_screen.dart';
import '../logic/saved_game.dart';
import '../widgets/ad_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _seenAdNoteKey = 'seen_ad_note';

  SavedGame? _savedGame;

  @override
  void initState() {
    super.initState();
    _maybeShowAdNote();
    _loadSavedGame();
  }

  Future<void> _loadSavedGame() async {
    final saved = await SavedGame.load();
    if (mounted) setState(() => _savedGame = saved);
  }

  void _resumeGame() {
    final saved = _savedGame;
    if (saved == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            GameScreen(difficulty: saved.difficulty, resume: saved),
      ),
    ).then((_) => _loadSavedGame());
  }

  /// On the very first launch, explain the banner ad and promise there
  /// will never be popup ads.
  Future<void> _maybeShowAdNote() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_seenAdNoteKey) ?? false) return;
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Welcome!'),
          content: const Text(
            'This app is completely free, and the small banner ad you\'ll '
            'see is what keeps it that way.\n\n'
            'Our promise: no popup ads, no forced videos, and nothing that '
            'interrupts your game. Ever.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                prefs.setBool(_seenAdNoteKey, true);
                Navigator.pop(context);
              },
              child: const Text('Got it'),
            ),
          ],
        ),
      );
    });
  }

  void _startGame(BuildContext context, String difficulty) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(difficulty: difficulty),
      ),
    ).then((_) => _loadSavedGame());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sudoku')),
      body: Column(
        children: [
          const AdBanner(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  if (_savedGame != null) ...[
                    SizedBox(
                      width: 200,
                      child: FilledButton.icon(
                        onPressed: _resumeGame,
                        icon: const Icon(Icons.play_arrow),
                        label: Text('Resume ${_savedGame!.difficulty} game'),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                  const Text(
                    'Choose Difficulty',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: () => _startGame(context, 'Easy'),
                      child: const Text('Easy'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: () => _startGame(context, 'Medium'),
                      child: const Text('Medium'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: () => _startGame(context, 'Hard'),
                      child: const Text('Hard'),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: 200,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const StatsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.bar_chart),
                      label: const Text('My Stats'),
                    ),
                  ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
