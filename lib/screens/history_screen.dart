
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/guess.dart';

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

    await _historyFuture;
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

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                    const Expanded(
                      child: Text(
                        'Guess History',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _clearHistory,
                      tooltip: 'Clear history',
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                Expanded(
                  child: FutureBuilder<List<Guess>>(
                    future: _historyFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Database Error:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 16,
                            ),
                          ),
                        );
                      }

                      final guesses = snapshot.data ?? [];

                      return Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF32158A),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.bar_chart,
                                  color: Color(0xFFB66AFF),
                                  size: 35,
                                ),
                                const SizedBox(width: 15),
                                const Expanded(
                                  child: Text(
                                    'Total Guesses',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${guesses.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 35,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          Expanded(
                            child: guesses.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No guesses yet.\nPlay a game to see your history.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 18,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: guesses.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final item = guesses[index];

                                      final correct =
                                          item.result == 'Correct';
                                      final high =
                                          item.result == 'Too High';

                                      final color = correct
                                          ? Colors.greenAccent
                                          : Colors.amber;

                                      final icon = correct
                                          ? Icons.check_circle
                                          : high
                                              ? Icons.arrow_upward
                                              : Icons.arrow_downward;

                                      return Container(
                                        padding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 17,
                                          vertical: 17,
                                        ),
                                        decoration: BoxDecoration(
                                          color: correct
                                              ? const Color(0xFF174B55)
                                              : const Color(0xFF29136E),
                                          borderRadius:
                                              BorderRadius.circular(22),
                                          border: Border.all(
                                            color: correct
                                                ? Colors.greenAccent
                                                    .withOpacity(.35)
                                                : Colors.white10,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 55,
                                              child: Text(
                                                '${item.number}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 27,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            CircleAvatar(
                                              radius: 19,
                                              backgroundColor: correct
                                                  ? Colors.green
                                                  : Colors.redAccent,
                                              child: Icon(
                                                icon,
                                                color: Colors.white,
                                                size: 23,
                                              ),
                                            ),
                                            const SizedBox(width: 13),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.result,
                                                    style: TextStyle(
                                                      color: color,
                                                      fontSize: 19,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    _formatDate(
                                                        item.createdAt),
                                                    style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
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
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF8B27F5),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton.icon(
                                onPressed: guesses.isEmpty
                                    ? null
                                    : _clearHistory,
                                icon: const Icon(Icons.delete),
                                label: const Text('Clear History'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF7025F5),
                                  foregroundColor: Colors.white,
                                ),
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
      ),
    );
  }
}
