import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await openDatabase(
      join(await getDatabasesPath(), 'langotter.db'),
      version: 1,
      onCreate: (db, version) async {

        // USERS
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT
          )
        ''');

        // DECKS
        await db.execute('''
          CREATE TABLE decks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL
          )
        ''');

        // CARDS
        await db.execute('''
          CREATE TABLE cards(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            deck_id INTEGER,
            frente TEXT,
            verso TEXT,
            exemplo TEXT,
            repeticoes INTEGER DEFAULT 0,

            FOREIGN KEY(deck_id)
            REFERENCES decks(id)
            ON DELETE CASCADE
          )
        ''');

        // ADMIN PADRÃO
        await db.insert(
          'users',
          {
            'username': 'admin',
            'password': '1234',
          },
        );

        // DECK EXEMPLO
        int deckId = await db.insert(
          'decks',
          {
            'nome': 'Japonês Básico',
          },
        );

        // CARD 1
        await db.insert(
          'cards',
          {
            'deck_id': deckId,
            'frente': '友達',
            'verso': 'Amigo',
            'exemplo': '私の友達です',
            'repeticoes': 0,
          },
        );

        // CARD 2
        await db.insert(
          'cards',
          {
            'deck_id': deckId,
            'frente': '猫',
            'verso': 'Gato',
            'exemplo': '猫が好きです',
            'repeticoes': 0,
          },
        );

        // CARD 3
        await db.insert(
          'cards',
          {
            'deck_id': deckId,
            'frente': '学校',
            'verso': 'Escola',
            'exemplo': '学校へ行きます',
            'repeticoes': 0,
          },
        );
      },
    );

    return _database!;
  }

  // ==========================
  // LOGIN
  // ==========================

  static Future<bool> login(
    String username,
    String password,
  ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    return result.isNotEmpty;
  }

  static Future<void> criarUsuario(
    String username,
    String password,
  ) async {
    final db = await database;

    await db.insert(
      'users',
      {
        'username': username,
        'password': password,
      },
    );
  }

  // ==========================
  // DECKS
  // ==========================

  static Future<int> criarDeck(
    String nome,
  ) async {
    final db = await database;

    return await db.insert(
      'decks',
      {
        'nome': nome,
      },
    );
  }

  static Future<List<Map<String, dynamic>>> listarDecks()
  async {
    final db = await database;

    return await db.query(
      'decks',
      orderBy: 'nome ASC',
    );
  }

  static Future<void> editarDeck(
    int id,
    String novoNome,
  ) async {
    final db = await database;

    await db.update(
      'decks',
      {
        'nome': novoNome,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> excluirDeck(
    int id,
  ) async {
    final db = await database;

    await db.delete(
      'cards',
      where: 'deck_id = ?',
      whereArgs: [id],
    );

    await db.delete(
      'decks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==========================
  // CARDS
  // ==========================

  static Future<int> criarCard({
    required int deckId,
    required String frente,
    required String verso,
    required String exemplo,
  }) async {
    final db = await database;

    return await db.insert(
      'cards',
      {
        'deck_id': deckId,
        'frente': frente,
        'verso': verso,
        'exemplo': exemplo,
        'repeticoes': 0,
      },
    );
  }

  static Future<List<Map<String, dynamic>>> listarCards(
    int deckId,
  ) async {
    final db = await database;

    return await db.query(
      'cards',
      where: 'deck_id = ?',
      whereArgs: [deckId],
      orderBy: 'id ASC',
    );
  }

  static Future<void> editarCard({
    required int id,
    required String frente,
    required String verso,
    required String exemplo,
  }) async {
    final db = await database;

    await db.update(
      'cards',
      {
        'frente': frente,
        'verso': verso,
        'exemplo': exemplo,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> excluirCard(
    int id,
  ) async {
    final db = await database;

    await db.delete(
      'cards',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==========================
  // SISTEMA ANKI
  // ==========================

  static Future<void> marcarFacil(
    int cardId,
  ) async {
    final db = await database;

    await db.update(
      'cards',
      {
        'repeticoes': 0,
      },
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }

  static Future<void> marcarMedio(
    int cardId,
  ) async {
    final db = await database;

    await db.update(
      'cards',
      {
        'repeticoes': 1,
      },
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }

  static Future<void> marcarDificil(
    int cardId,
  ) async {
    final db = await database;

    await db.update(
      'cards',
      {
        'repeticoes': 3,
      },
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }

  static Future<List<Map<String, dynamic>>> obterFilaRevisao(
    int deckId,
  ) async {
    final db = await database;

    final cards = await db.query(
      'cards',
      where: 'deck_id = ?',
      whereArgs: [deckId],
    );

    List<Map<String, dynamic>> fila = [];

    for (final card in cards) {
      fila.add(card);

      int repeticoes =
          (card['repeticoes'] as int?) ?? 0;

      for (int i = 0; i < repeticoes; i++) {
        fila.add(Map<String, dynamic>.from(card));
      }
    }

    return fila;
  }
}
