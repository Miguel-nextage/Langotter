import 'package:flutter/material.dart';
import '../database.dart';
import 'deck_page.dart';

class DecksPage extends StatefulWidget {
  const DecksPage({super.key});

  @override
  State<DecksPage> createState() => _DecksPageState();
}

class _DecksPageState extends State<DecksPage> {
  List<Map<String, dynamic>> decks = [];

  @override
  void initState() {
    super.initState();
    carregarDecks();
  }

  Future<void> carregarDecks() async {
    final resultado = await DatabaseService.listarDecks();
    setState(() {
      decks = resultado;
    });
  }

  void mostrarCriarDeck() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Novo Deck"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: "Nome do deck",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final nome = controller.text.trim();
                if (nome.isEmpty) return;

                await DatabaseService.criarDeck(nome); // 1. salva
                Navigator.pop(context);                // 2. fecha
                carregarDecks();                       // 3. recarrega
              },
              child: const Text("Criar"),
            ),
          ],
        );
      },
    );
  }

  void editarDeck(int id, String nomeAtual) {
    final controller = TextEditingController(text: nomeAtual);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Editar Deck"),
          content: TextField(
            controller: controller,
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final nome = controller.text.trim();
                if (nome.isEmpty) return;

                await DatabaseService.editarDeck(id, nome); // 1. salva
                Navigator.pop(context);                      // 2. fecha
                carregarDecks();                             // 3. recarrega
              },
              child: const Text("Salvar"),
            ),
          ],
        );
      },
    );
  }

  Future<void> excluirDeck(int id) async {
    await DatabaseService.excluirDeck(id);
    carregarDecks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Decks"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: mostrarCriarDeck,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: decks.length,
        itemBuilder: (context, index) {
          final deck = decks[index];
          return Card(
            child: ListTile(
              title: Text(deck["nome"]),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DeckPage(
                      deckId: deck["id"],
                      deckNome: deck["nome"],
                    ),
                  ),
                );
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => editarDeck(deck["id"], deck["nome"]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => excluirDeck(deck["id"]),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}