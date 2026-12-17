import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/database_helper.dart';
import '../models/guess.dart';
import '../services/score_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const String _startMessage = 'Enter a number and make your guess!';

  final TextEditingController _controller = TextEditingController();
  final DatabaseHelper _database = DatabaseHelper.instance;

  late int _secretNumber;
  late int _gameId; // is game ki unique ID (history mein grouping ke liye)

  String _message = _startMessage;
  String _result = '';

  int _attempts = 0;
  int _bestScore = 0; // sab games mein se sab se kam attempts (0 = koi nahi)
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _secretNumber = Random().nextInt(100) + 1;
    _gameId = DateTime.now().millisecondsSinceEpoch;
    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await ScoreStore.loadBest();
    if (!mounted) return;
    setState(() => _bestScore = best);
  }

  Future<void> _checkGuess() async {
    if (_won) {
      setState(() {
        _result = '';
        _message = 'You already won! Start a new game.';
      });
      return;
    }

    final guess = int.tryParse(_controller.text.trim());

    if (guess == null || guess < 1 || guess > 100) {
      setState(() {
        _result = '';
        _message = 'Please enter a number from 1 to 100.';
      });
      return;
    }

    setState(() {
      _attempts++;

      if (guess == _secretNumber) {
        _result = 'Correct';
        _message = 'Correct! You guessed it in '
            '$_attempts ${_attempts == 1 ? 'attempt' : 'attempts'}!';
        _won = true;
      } else if (guess > _secretNumber) {
        _result = 'Too High';
        _message = 'Too High! Try a lower number.';
      } else {
        _result = 'Too Low';
        _message = 'Too Low! Try a higher number.';
      }
    });

    _controller.clear();

    final result = _result;
    final won = _won;
    final attempts = _attempts;
    final gameId = _gameId;

    // Guess database mein save karo
    try {
      await _database.insertGuess(
        Guess(
          number: guess,
          result: result,
          createdAt: DateTime.now().toIso8601String(),
          gameId: gameId,
        ),
      );
    } catch (e) {
      debugPrint('Database error: $e');
    }

    // Jeetne par best score update karo
    if (won) {
      final best = await ScoreStore.saveIfBetter(attempts);
      if (!mounted) return;
      setState(() => _bestScore = best);
    }
  }

  void _newGame() {
    setState(() {
      _secretNumber = Random().nextInt(100) + 1;
      _gameId = DateTime.now().millisecondsSinceEpoch;
      _attempts = 0;
      _won = false;
      _result = '';
      _message = _startMessage;
    });
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final Color resultColor = _result == 'Correct'
        ? p.success
        : _result == 'Too High'
            ? p.high
            : _result == 'Too Low'
                ? p.low
                : p.accent;

    final outlineBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: p.outline, width: 3),
    );

    return Scaffold(
      body: GradientBackground(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
          child: FillScroll(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back_ios, color: p.textPrimary),
                    ),
                    const Spacer(),
                    Text(
                      'Game',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    const ThemeToggleButton(),
                  ],
                ),

                const Spacer(),

                const Text('🧠', style: TextStyle(fontSize: 110)),

                const SizedBox(height: 18),

                Text(
                  'Enter your guess:',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: _controller,
                  enabled: !_won,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  style: TextStyle(
                    color: p.inputText,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter a number...',
                    hintStyle: TextStyle(color: p.inputHint),
                    filled: true,
                    fillColor: p.inputFill,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 19,
                      horizontal: 18,
                    ),
                    suffixIcon: Icon(Icons.dialpad, color: p.outline),
                    border: outlineBorder,
                    enabledBorder: outlineBorder,
                    focusedBorder: outlineBorder,
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: p.outline.withValues(alpha: .4),
                        width: 3,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _checkGuess(),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton.icon(
                    onPressed: _won ? null : _checkGuess,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text(
                      'Guess',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: p.border, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 42)),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          _message,
                          style: TextStyle(
                            color: resultColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 17,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: p.cardAlt,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _stat(p, '🎯', 'Attempts', '$_attempts')),
                      Container(width: 1, height: 48, color: p.border),
                      Expanded(
                        child: _stat(
                          p,
                          '🏆',
                          'Best Score',
                          _bestScore == 0 ? '-' : '$_bestScore',
                        ),
                      ),
                    ],
                  ),
                ),

                if (_won) ...[
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: _newGame,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Play Again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: p.success,
                      foregroundColor:
                          Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF052E16)
                              : Colors.white,
                    ),
                  ),
                ],

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(AppPalette p, String emoji, String label, String value) {
    return Column(
      children: [
        Text(
          '$emoji  $label',
          style: TextStyle(color: p.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
