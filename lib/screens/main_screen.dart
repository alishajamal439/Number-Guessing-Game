import 'package:flutter/material.dart';
import 'game_screen.dart';
import 'history_screen.dart';

const Color pageTop = Color(0xFF100044);
const Color pageMid = Color(0xFF240078);
const Color purple = Color(0xFF7025F5);
const Color lavender = Color(0xFFB66AFF);

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [pageTop, pageMid, pageTop],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(25, 12, 25, 20),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: () => showAboutDialog(
                      context: context,
                      applicationName: 'Number Guessing Game',
                      applicationVersion: '1.0',
                      children: const [
                        Text('Guess the secret number between 1 and 100.'),
                      ],
                    ),
                    icon: const Icon(Icons.settings, color: Colors.white, size: 30),
                  ),
                ),
                const Spacer(),
                const Text('🎯', style: TextStyle(fontSize: 112)),
                const SizedBox(height: 12),
                const Text('Number', style: TextStyle(
                  color: Colors.white, fontSize: 43, fontWeight: FontWeight.bold,
                )),
                const Text('Guessing Game', textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.amber, fontSize: 34, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                const Text('Guess the number between\n1 and 100!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 19, height: 1.4)),
                const SizedBox(height: 38),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const GameScreen())),
                    icon: const Icon(Icons.play_arrow, size: 30),
                    label: const Text('Play Game', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple, foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const HistoryScreen())),
                    icon: const Icon(Icons.history, size: 26),
                    label: const Text('View History', style: TextStyle(fontSize: 20)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: lavender, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ),
                const Spacer(),
                const Text('⭐  Think • Guess • Win  ⭐',
                  style: TextStyle(color: Colors.white, fontSize: 17)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
