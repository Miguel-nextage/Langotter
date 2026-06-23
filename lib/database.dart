import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  static Database? _database;

  // In-memory fallback for web
  static final List<Map<String, dynamic>> _webUsers = [
    {'id': 1, 'username': 'admin', 'password': '1234'},
  ];
  static int _webUserIdCounter = 1;

  static final List<Map<String, dynamic>> _webDecks = [
    {'id': 1, 'nome': 'Japonês Básico'},
  ];
  static int _webDeckIdCounter = 1;

  static final List<Map<String, dynamic>> _webCards = [
    {
      'id': 1,
      'deck_id': 1,
      'frente': '友達',
      'verso': 'Amigo',
      'exemplo': '私の友達です',
      'repeticoes': 0,
    },
  ];
  static int _webCardIdCounter = 1;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    if (kIsWeb) {
      throw UnsupportedError('sqflite is not supported on the web');
    }

    _database = await openDatabase(
      join(await getDatabasesPath(), 'langotter.db'),
      version: 1,
      onCreate: (db, version) async {

        // USERS
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT,
            email TEXT,
            avatar TEXT,
            plano TEXT DEFAULT 'free'
          )
        ''');

        // COMUNIDADES
        await db.execute('''
          CREATE TABLE communities(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            idioma TEXT NOT NULL,
            descricao TEXT,
            imagem TEXT,
            membros INTEGER DEFAULT 0,
            criado_em TEXT
          )
        ''');

        // SÉRIES/FILMES
        await db.execute('''
          CREATE TABLE series(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            idioma TEXT NOT NULL,
            descricao TEXT,
            imagem TEXT,
            comunidade_id INTEGER,
            FOREIGN KEY(comunidade_id) REFERENCES communities(id) ON DELETE CASCADE
          )
        ''');

        // CENAS
        await db.execute('''
          CREATE TABLE scenes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            series_id INTEGER NOT NULL,
            numero INTEGER,
            titulo TEXT,
            duracao INTEGER,
            video_url TEXT,
            FOREIGN KEY(series_id) REFERENCES series(id) ON DELETE CASCADE
          )
        ''');

        // LEGENDAS INTERATIVAS
        await db.execute('''
          CREATE TABLE subtitles(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            scene_id INTEGER NOT NULL,
            tempo_inicio REAL,
            tempo_fim REAL,
            texto TEXT,
            traducao TEXT,
            FOREIGN KEY(scene_id) REFERENCES scenes(id) ON DELETE CASCADE
          )
        ''');

        // DICIONÁRIO
        await db.execute('''
          CREATE TABLE dictionary(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            palavra TEXT NOT NULL,
            idioma TEXT,
            definicao TEXT,
            contexto TEXT,
            exemplo TEXT,
            imagem TEXT
          )
        ''');

        // DECKS
        await db.execute('''
          CREATE TABLE decks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT NOT NULL,
            usuario_id INTEGER,
            FOREIGN KEY(usuario_id) REFERENCES users(id) ON DELETE CASCADE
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

        // ATIVIDADES
        await db.execute('''
          CREATE TABLE activities(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            usuario_id INTEGER,
            scene_id INTEGER,
            tipo TEXT,
            pergunta TEXT,
            resposta_usuario TEXT,
            resposta_correta TEXT,
            analise_ia TEXT,
            concluida INTEGER DEFAULT 0,
            data_conclusao TEXT,
            FOREIGN KEY(usuario_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY(scene_id) REFERENCES scenes(id) ON DELETE CASCADE
          )
        ''');

        // PROGRESSO DO USUÁRIO
        await db.execute('''
          CREATE TABLE user_progress(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            usuario_id INTEGER,
            comunidade_id INTEGER,
            nivel INTEGER DEFAULT 1,
            pontos INTEGER DEFAULT 0,
            FOREIGN KEY(usuario_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY(comunidade_id) REFERENCES communities(id) ON DELETE CASCADE
          )
        ''');

        // ADMIN PADRÃO
        await db.insert(
          'users',
          {
            'username': 'admin',
            'password': '1234',
            'email': 'admin@langotter.com',
            'plano': 'pro',
          },
        );

        // COMUNIDADE EXEMPLO
        int communityId = await db.insert(
          'communities',
          {
            'nome': 'Inglês com Séries',
            'idioma': 'Inglês',
            'descricao': 'Aprenda inglês através de séries internacionais',
            'membros': 1250,
          },
        );

        // SÉRIE EXEMPLO
        int seriesId = await db.insert(
          'series',
          {
            'titulo': 'Breaking Bad',
            'idioma': 'Inglês',
            'descricao': 'Drama americano sobre um professor de química',
            'comunidade_id': communityId,
          },
        );

        // CENA EXEMPLO
        int sceneId = await db.insert(
          'scenes',
          {
            'series_id': seriesId,
            'numero': 1,
            'titulo': 'Pilot',
            'duracao': 58,
          },
        );

        // LEGENDAS EXEMPLO
        await db.insert('subtitles', {
          'scene_id': sceneId,
          'tempo_inicio': 0.0,
          'tempo_fim': 5.0,
          'texto': 'My name is Walter Hartwell White.',
          'traducao': 'Meu nome é Walter Hartwell White.',
        });

        // DECK EXEMPLO
        int deckId = await db.insert(
          'decks',
          {
            'nome': 'Inglês Básico',
            'usuario_id': 1,
          },
        );

        // CARDS EXEMPLO
        await db.insert(
          'cards',
          {
            'deck_id': deckId,
            'frente': 'Hello',
            'verso': 'Olá',
            'exemplo': 'Hello, my name is Walter.',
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
    if (kIsWeb) {
      return _webUsers.any((u) => u['username'] == username && u['password'] == password);
    }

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
    if (kIsWeb) {
      _webUserIdCounter++;
      _webUsers.add({
        'id': _webUserIdCounter,
        'username': username,
        'password': password,
      });
      return;
    }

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
    if (kIsWeb) {
      _webDeckIdCounter++;
      final id = _webDeckIdCounter;
      _webDecks.add({'id': id, 'nome': nome});
      return id;
    }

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
    if (kIsWeb) {
      final copy = List<Map<String, dynamic>>.from(_webDecks);
      copy.sort((a, b) => (a['nome'] as String).compareTo(b['nome'] as String));
      return copy;
    }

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
    if (kIsWeb) {
      final deck = _webDecks.firstWhere((d) => d['id'] == id, orElse: () => {});
      if (deck.isNotEmpty) deck['nome'] = novoNome;
      return;
    }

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
    if (kIsWeb) {
      _webCards.removeWhere((c) => c['deck_id'] == id);
      _webDecks.removeWhere((d) => d['id'] == id);
      return;
    }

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
    if (kIsWeb) {
      _webCardIdCounter++;
      final id = _webCardIdCounter;
      _webCards.add({
        'id': id,
        'deck_id': deckId,
        'frente': frente,
        'verso': verso,
        'exemplo': exemplo,
        'repeticoes': 0,
      });
      return id;
    }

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
    if (kIsWeb) {
      return _webCards.where((c) => c['deck_id'] == deckId).toList()
        ..sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
    }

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
    if (kIsWeb) {
      final card = _webCards.firstWhere((c) => c['id'] == id, orElse: () => {});
      if (card.isNotEmpty) {
        card['frente'] = frente;
        card['verso'] = verso;
        card['exemplo'] = exemplo;
      }
      return;
    }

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
    if (kIsWeb) {
      _webCards.removeWhere((c) => c['id'] == id);
      return;
    }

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
    if (kIsWeb) {
      final card = _webCards.firstWhere((c) => c['id'] == cardId, orElse: () => {});
      if (card.isNotEmpty) card['repeticoes'] = 0;
      return;
    }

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
    if (kIsWeb) {
      final card = _webCards.firstWhere((c) => c['id'] == cardId, orElse: () => {});
      if (card.isNotEmpty) card['repeticoes'] = 1;
      return;
    }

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
    if (kIsWeb) {
      final card = _webCards.firstWhere((c) => c['id'] == cardId, orElse: () => {});
      if (card.isNotEmpty) card['repeticoes'] = 3;
      return;
    }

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
    if (kIsWeb) {
      final cards = _webCards.where((c) => c['deck_id'] == deckId).toList();

      List<Map<String, dynamic>> fila = [];

      for (final card in cards) {
        fila.add(Map<String, dynamic>.from(card));

        int repeticoes = (card['repeticoes'] as int?) ?? 0;

        for (int i = 0; i < repeticoes; i++) {
          fila.add(Map<String, dynamic>.from(card));
        }
      }

      return fila;
    }

    final db = await database;

    final cards = await db.query(
      'cards',
      where: 'deck_id = ?',
      whereArgs: [deckId],
    );

    List<Map<String, dynamic>> fila = [];

    for (final card in cards) {
      fila.add(card);

      int repeticoes = (card['repeticoes'] as int?) ?? 0;

      for (int i = 0; i < repeticoes; i++) {
        fila.add(Map<String, dynamic>.from(card));
      }
    }

    return fila;
  }

  // ==========================
  // COMUNIDADES
  // ==========================

  static Future<List<Map<String, dynamic>>> listarComunidades() async {
    if (kIsWeb) return [];
    final db = await database;
    return await db.query('communities', orderBy: 'nome ASC');
  }

  static Future<int> criarComunidade({
    required String nome,
    required String idioma,
    String? descricao,
    String? imagem,
  }) async {
    if (kIsWeb) return 0;
    final db = await database;
    return await db.insert('communities', {
      'nome': nome,
      'idioma': idioma,
      'descricao': descricao,
      'imagem': imagem,
      'criado_em': DateTime.now().toIso8601String(),
    });
  }

  // ==========================
  // SÉRIES/FILMES
  // ==========================

  static Future<List<Map<String, dynamic>>> listarSeries(int comunidadeId) async {
    if (kIsWeb) return [];
    final db = await database;
    return await db.query(
      'series',
      where: 'comunidade_id = ?',
      whereArgs: [comunidadeId],
    );
  }

  static Future<int> criarSeries({
    required String titulo,
    required String idioma,
    required int comunidadeId,
    String? descricao,
    String? imagem,
  }) async {
    if (kIsWeb) return 0;
    final db = await database;
    return await db.insert('series', {
      'titulo': titulo,
      'idioma': idioma,
      'comunidade_id': comunidadeId,
      'descricao': descricao,
      'imagem': imagem,
    });
  }

  // ==========================
  // CENAS
  // ==========================

  static Future<List<Map<String, dynamic>>> listarCenas(int seriesId) async {
    if (kIsWeb) return [];
    final db = await database;
    return await db.query(
      'scenes',
      where: 'series_id = ?',
      whereArgs: [seriesId],
      orderBy: 'numero ASC',
    );
  }

  static Future<int> criarCena({
    required int seriesId,
    required int numero,
    required String titulo,
    required int duracao,
    String? videoUrl,
  }) async {
    if (kIsWeb) return 0;
    final db = await database;
    return await db.insert('scenes', {
      'series_id': seriesId,
      'numero': numero,
      'titulo': titulo,
      'duracao': duracao,
      'video_url': videoUrl,
    });
  }

  // ==========================
  // LEGENDAS
  // ==========================

  static Future<List<Map<String, dynamic>>> listarLegendas(int cenaId) async {
    if (kIsWeb) return [];
    final db = await database;
    return await db.query(
      'subtitles',
      where: 'scene_id = ?',
      whereArgs: [cenaId],
      orderBy: 'tempo_inicio ASC',
    );
  }

  // ==========================
  // ATIVIDADES
  // ==========================

  static Future<List<Map<String, dynamic>>> listarAtividades(int usuarioId) async {
    if (kIsWeb) return [];
    final db = await database;
    return await db.query(
      'activities',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'data_conclusao DESC',
    );
  }

  static Future<void> registrarAtividade({
    required int usuarioId,
    required int cenaId,
    required String tipo,
    required String pergunta,
    required String respostaUsuario,
    required String respostaCorreta,
    String? analiseIA,
  }) async {
    if (kIsWeb) return;
    final db = await database;
    await db.insert('activities', {
      'usuario_id': usuarioId,
      'scene_id': cenaId,
      'tipo': tipo,
      'pergunta': pergunta,
      'resposta_usuario': respostaUsuario,
      'resposta_correta': respostaCorreta,
      'analise_ia': analiseIA,
      'concluida': 1,
      'data_conclusao': DateTime.now().toIso8601String(),
    });
  }
}