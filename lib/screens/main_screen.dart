import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../widgets/app_widgets.dart';
import 'game_screen.dart';
import 'history_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  void _openSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final p = sheetContext.palette;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeController.instance,
              builder: (context, mode, child) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appearance',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (selection) =>
                            ThemeController.instance.setMode(selection.first),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.info_outline, color: p.textPrimary),
                      title: Text(
                        'About',
                        style: TextStyle(color: p.textPrimary),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showAboutDialog(
                          context: context,
                          applicationName: 'Number Guessing Game',
                          applicationVersion: '1.0',
                          children: const [
                            Text('Guess the secret number between 1 and 100.'),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      body: GradientBackground(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(25, 12, 25, 20),
          child: FillScroll(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ThemeToggleButton(),
                      IconButton(
                        tooltip: 'Settings',
                        onPressed: () => _openSettings(context),
                        icon: Icon(
                          Icons.settings,
                          color: p.textPrimary,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const Text('🎯', style: TextStyle(fontSize: 112)),
                const SizedBox(height: 12),
                Text(
                  'Number',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 43,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Guessing Game',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.accent,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Guess the number between\n1 and 100!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 19,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 38),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GameScreen()),
                    ),
                    icon: const Icon(Icons.play_arrow, size: 30),
                    label: const Text(
                      'Play Game',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const HistoryScreen()),
                    ),
                    icon: const Icon(Icons.history, size: 26),
                    label: const Text(
                      'View History',
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '⭐  Think • Guess • Win  ⭐',
                  style: TextStyle(color: p.textPrimary, fontSize: 17),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
