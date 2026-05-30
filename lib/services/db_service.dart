import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/flashcard.dart';

class DBService {
  static final DBService instance = DBService._init();
  static Database? _database;

  DBService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flashcards.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE decks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        topic TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        totalCards INTEGER DEFAULT 0,
        knownCards INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE flashcards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        deckId TEXT NOT NULL,
        question TEXT NOT NULL,
        answer TEXT NOT NULL,
        conocida INTEGER DEFAULT 0,
        FOREIGN KEY (deckId) REFERENCES decks(id)
      )
    ''');
  }

  // DECKS
  Future<void> insertDeck(Deck deck) async {
    final db = await database;
    await db.insert(
      'decks',
      deck.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Deck>> getDecks() async {
    final db = await database;
    final result = await db.query('decks', orderBy: 'createdAt DESC');
    return result.map((map) => Deck.fromMap(map)).toList();
  }

  Future<void> deleteDeck(String deckId) async {
    final db = await database;
    await db.delete('decks', where: 'id = ?', whereArgs: [deckId]);
    await db.delete('flashcards', where: 'deckId = ?', whereArgs: [deckId]);
  }

  Future<void> updateDeckStats(String deckId) async {
    final db = await database;
    final total =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM flashcards WHERE deckId = ?',
            [deckId],
          ),
        ) ??
        0;
    final known =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM flashcards WHERE deckId = ? AND conocida = 1',
            [deckId],
          ),
        ) ??
        0;
    await db.update(
      'decks',
      {'totalCards': total, 'knownCards': known},
      where: 'id = ?',
      whereArgs: [deckId],
    );
  }

  // FLASHCARDS
  Future<void> insertFlashcard(Flashcard card) async {
    final db = await database;
    await db.insert(
      'flashcards',
      card.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Flashcard>> getFlashcards(String deckId) async {
    final db = await database;
    final result = await db.query(
      'flashcards',
      where: 'deckId = ?',
      whereArgs: [deckId],
    );
    return result.map((map) => Flashcard.fromMap(map)).toList();
  }

  Future<void> updateFlashcard(Flashcard card) async {
    final db = await database;
    await db.update(
      'flashcards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }
}
