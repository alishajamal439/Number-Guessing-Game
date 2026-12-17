import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/guess.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'guesses.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE guesses(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            number INTEGER NOT NULL,
            result TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            gameId INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
      // Version 1 -> 2: purana data mehfooz rehta hai,
      // purane guesses gameId = 0 ke saath "Older guesses" mein aate hain.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE guesses ADD COLUMN gameId INTEGER NOT NULL DEFAULT 0',
          );
        }
      },
    );
  }

  Future<int> insertGuess(Guess guess) async {
    final db = await database;

    return await db.insert(
      'guesses',
      guess.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Guess>> getGuesses() async {
    final db = await database;

    final rows = await db.query(
      'guesses',
      orderBy: 'id DESC',
    );

    return rows.map((row) => Guess.fromMap(row)).toList();
  }

  Future<int> getTotalGuesses() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM guesses',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('guesses');
  }
}
