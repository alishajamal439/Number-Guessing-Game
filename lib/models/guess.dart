class Guess {
  final int? id;
  final int number;
  final String result;
  final String createdAt;

  /// Har game ki alag ID (game shuru hone ka waqt, milliseconds mein).
  /// 0 ka matlab purane guesses jo gameId aane se pehle save hue the.
  final int gameId;

  const Guess({
    this.id,
    required this.number,
    required this.result,
    required this.createdAt,
    this.gameId = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'result': result,
      'createdAt': createdAt,
      'gameId': gameId,
    };
  }

  factory Guess.fromMap(Map<String, dynamic> map) {
    return Guess(
      id: map['id'] as int?,
      number: map['number'] as int,
      result: map['result'] as String,
      createdAt: map['createdAt'] as String,
      gameId: (map['gameId'] as int?) ?? 0,
    );
  }
}
