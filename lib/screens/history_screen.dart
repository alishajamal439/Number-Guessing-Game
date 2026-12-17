import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/guess.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

/// Aik game ke saare guesses.
class _GameGroup {
  _GameGroup(this.gameId, this.guesses);

  final int gameId; // 0 = purane guesses (gameId se pehle ke)
  final List<Guess> guesses; // purane se naya (chronological)

  bool get isLegacy => gameId == 0;
  bool get won => guesses.any((g) => g.result == 'Correct');
  String get startedAt => guesses.first.createdAt;
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final DatabaseHelper _database = DatabaseHelper.instance;

  late Future<List<Guess>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    _historyFuture = _database.getGuesses();
  }

  Future<void> _refreshHistory() async {
    setState(() {
      _loadHistory();
    });

    try {
      await _historyFuture;
    } catch (_) {
      // Error FutureBuilder khud dikha deta hai
    }
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('All saved games and guesses will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _clearHistory();
    }
  }

  Future<void> _clearHistory() async {
    try {
      await _database.clearHistory();

      if (!mounted) return;

      setState(() {
        _loadHistory();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Database Error: $e')),
      );
    }
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value)?.toLocal();

    if (date == null) return value;

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day}/${date.month}/${date.year} - $hour:$minute $period';
  }

  /// Guesses ko gameId ke hisaab se group karta hai (naya game sab se upar).
  List<_GameGroup> _groupByGame(List<Guess> guesses) {
    final map = <int, List<Guess>>{};

    for (final guess in guesses) {
      map.putIfAbsent(guess.gameId, () => []).add(guess);
    }

    final groups = map.entries
        .map((e) => _GameGroup(e.key, e.value.reversed.toList()))
        .toList();

    groups.sort((a, b) => b.gameId.compareTo(a.gameId));
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      body: GradientBackground(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_ios, color: p.textPrimary),
                  ),
                  Expanded(
                    child: Text(
                      'Guess History',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const ThemeToggleButton(),
                ],
              ),

              const SizedBox(height: 15),

              Expanded(
                child: FutureBuilder<List<Guess>>(
                  future: _historyFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Database Error:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: p.error, fontSize: 16),
                        ),
                      );
                    }

                    final guesses = snapshot.data ?? [];
                    final groups = _groupByGame(guesses);

                    // Purane (gameId = 0) ke ilawa kitne games hain,
                    // taake "Game #N" ginti sahi rahe.
                    final numberedCount =
                        groups.where((g) => !g.isLegacy).length;

                    return Column(
                      children: [
                        _buildStats(p, groups.length, guesses.length),

                        const SizedBox(height: 18),

                        Expanded(
                          child: guesses.isEmpty
                              ? Center(
                                  child: Text(
                                    'No guesses yet.\nPlay a game to see your history.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 18,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: groups.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 22),
                                  itemBuilder: (context, index) {
                                    final group = groups[index];
                                    final number = numberedCount - index;
                                    return _buildGroup(p, group, number);
                                  },
                                ),
                        ),

                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _refreshHistory,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: guesses.isEmpty ? null : _confirmClear,
                              icon: const Icon(Icons.delete),
                              label: const Text('Clear History'),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStats(AppPalette p, int games, int guesses) {
    Widget stat(IconData icon, String label, int value) {
      return Expanded(
        child: Column(
          children: [
            Icon(icon, color: p.outline, size: 30),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: p.cardAlt,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          stat(Icons.sports_esports, 'Total Games', games),
          Container(width: 1, height: 60, color: p.border),
          stat(Icons.bar_chart, 'Total Guesses', guesses),
        ],
      ),
    );
  }

  Widget _buildGroup(AppPalette p, _GameGroup group, int number) {
    final title = group.isLegacy ? 'Older guesses' : 'Game #$number';
    final badgeColor = group.won ? p.success : p.accent;
    final badgeText = group.won
        ? 'Won in ${group.guesses.length}'
        : '${group.guesses.length} tries • Not finished';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(group.startedAt),
                      style: TextStyle(color: p.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor.withValues(alpha: .5)),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final guess in group.guesses) ...[
          _buildGuessTile(p, guess),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildGuessTile(AppPalette p, Guess item) {
    final correct = item.result == 'Correct';
    final high = item.result == 'Too High';

    final color = correct
        ? p.success
        : high
            ? p.high
            : p.low;

    final icon = correct
        ? Icons.check_circle
        : high
            ? Icons.arrow_upward
            : Icons.arrow_downward;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      decoration: BoxDecoration(
        color: correct ? p.successBg : p.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: correct
              ? p.success.withValues(alpha: .45)
              : p.border.withValues(alpha: .5),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 55,
            child: Text(
              '${item.number}',
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          CircleAvatar(
            radius: 19,
            backgroundColor: color.withValues(alpha: .18),
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.result,
                  style: TextStyle(
                    color: color,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDate(item.createdAt),
                  style: TextStyle(color: p.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
