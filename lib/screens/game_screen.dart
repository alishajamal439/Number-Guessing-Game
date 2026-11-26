
import 'dart:math';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/guess.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final TextEditingController _controller = TextEditingController();
  final DatabaseHelper _database = DatabaseHelper.instance;

  final int _secretNumber = Random().nextInt(100) + 1;

  String _message = 'Enter a number and make your guess!';
  String _result = '';

  int _attempts = 0;
  int _bestScore = 0;
  bool _won = false;
  bool _isSaving = false;

  Future<void> _checkGuess() async {
    if (_isSaving) return;

    final guess = int.tryParse(_controller.text.trim());

    if (guess == null || guess < 1 || guess > 100) {
      setState(() {
        _message = 'Please enter a number from 1 to 100.';
      });
      return;
    }

    if (_won) {
      setState(() {
        _message = 'You already won! Start a new game.';
      });
      return;
    }

    _attempts++;

    if (guess == _secretNumber) {
      _result = 'Correct';
      _message = 'Correct! You guessed the number!';
      _won = true;
      _bestScore = _attempts;
    } else if (guess > _secretNumber) {
      _result = 'Too High';
      _message = 'Too High! Try a lower number.';
    } else {
      _result = 'Too Low';
      _message = 'Too Low! Try a higher number.';
    }

    // Update UI immediately
    setState(() {});
    _controller.clear();

    // Save guess in database
    try {
      await _database.insertGuess(
        Guess(
          number: guess,
          result: _result,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    } catch (e) {
      debugPrint('Database error: $e');
    }
  }

  void _newGame() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const GameScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color resultColor = _result == 'Correct'
        ? Colors.greenAccent
        : _result == 'Too High'
            ? Colors.orangeAccent
            : Colors.amber;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF100044),
              Color(0xFF240078),
              Color(0xFF100044),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Game',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    const Text('🏆', style: TextStyle(fontSize: 30)),
                  ],
                ),

                const Spacer(),

                const Text('🧠', style: TextStyle(fontSize: 125)),

                const SizedBox(height: 18),

                const Text(
                  'Enter your guess:',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF240078),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter a number...',
                    hintStyle: const TextStyle(color: Colors.black45),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 19,
                      horizontal: 18,
                    ),
                    suffixIcon: const Icon(
                      Icons.dialpad,
                      color: Color(0xFF240078),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: Color(0xFFB66AFF),
                        width: 3,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: Color(0xFFB66AFF),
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
                    onPressed: _checkGuess,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text(
                      'Guess',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B27F5),
                      foregroundColor: Colors.white,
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
                    color: const Color(0xFF211064),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: const Color(0xFF7025F5),
                      width: 2,
                    ),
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
                    color: const Color(0xFF32158A),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _stat(
                          '🎯',
                          'Attempts',
                          '$_attempts',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 48,
                        color: Colors.white24,
                      ),
                      Expanded(
                        child: _stat(
                          '🏆',
                          'Best Score',
                          '$_bestScore',
                        ),
                      ),
                    ],
                  ),
                ),

                if (_won) ...[
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: _newGame,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Play Again'),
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

  Widget _stat(String emoji, String label, String value) {
    return Column(
      children: [
        Text(
          '$emoji  $label',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
