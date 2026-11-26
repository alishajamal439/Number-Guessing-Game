class Guess {
  final int? id;
  final int number;
  final String result;
  final String createdAt;

  const Guess({
    this.id,
    required this.number,
    required this.result,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'result': result,
      'createdAt': createdAt,
    };
  }

  factory Guess.fromMap(Map<String, dynamic> map) {
    return Guess(
      id: map['id'] as int?,
      number: map['number'] as int,
      result: map['result'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}
