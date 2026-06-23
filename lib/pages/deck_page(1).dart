import 'package:flutter/material.dart';
import '../database.dart';
import 'review_page.dart';

class DeckPage extends StatefulWidget {
  final int deckId;
  final String deckNome;

  const DeckPage({
    super.key,
    required this.deckId,
    required this.deckNome,
  });

  @override
  State<DeckPage> createState() => _DeckPageState();
}

class _DeckPageState extends State<DeckPage> {
  List<Map<String, dynamic>> _cards = [];

  @override
  void initState() {
    super.initState();
    _carregarCards();
  }

  Future<void> _carregarCards() async {
    final cards = await DatabaseService.listarCards(widget.deckId);
    setState(() {
      _cards = cards;
    });
  }

  // -------------------------------------------------------
  // CRIAR CARD
  // -------------------------------------------------------
  void _abrirDialogCriar() {
    final frenteCtrl = TextEditingController();
    final versoCtrl = TextEditingController();
    final exemploCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Novo Card'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: frenteCtrl,
              decoration: const InputDecoration(labelText: 'Frente'),
            ),
            TextField(
              controller: versoCtrl,
              decoration: const InputDecoration(labelText: 'Verso'),
            ),
            TextField(
              controller: exemploCtrl,
              decoration: const InputDecoration(labelText: 'Exemplo'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final frente = frenteCtrl.text.trim();
              final verso = versoCtrl.text.trim();
              final exemplo = exemploCtrl.text.trim();

              if (frente.isEmpty || verso.isEmpty) return;

              await DatabaseService.criarCard(
                deckId: widget.deckId,
                frente: frente,
                verso: verso,
                exemplo: exemplo,
              );

              if (mounted) Navigator.pop(context);
              _carregarCards();
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // EDITAR CARD
  // -------------------------------------------------------
  void _abrirDialogEditar(Map<String, dynamic> card) {
    final frenteCtrl = TextEditingController(text: card['frente'] as String);
    final versoCtrl = TextEditingController(text: card['verso'] as String);
    final exemploCtrl =
        TextEditingController(text: card['exemplo'] as String? ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar Card'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: frenteCtrl,
              decoration: const InputDecoration(labelText: 'Frente'),
            ),
            TextField(
              controller: versoCtrl,
              decoration: const InputDecoration(labelText: 'Verso'),
            ),
            TextField(
              controller: exemploCtrl,
              decoration: const InputDecoration(labelText: 'Exemplo'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final frente = frenteCtrl.text.trim();
              final verso = versoCtrl.text.trim();
              final exemplo = exemploCtrl.text.trim();

              if (frente.isEmpty || verso.isEmpty) return;

              await DatabaseService.editarCard(
                id: card['id'] as int,
                frente: frente,
                verso: verso,
                exemplo: exemplo,
              );

              if (mounted) Navigator.pop(context);
              _carregarCards();
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------
  // EXCLUIR CARD
  // -------------------------------------------------------
  Future<void> _excluirCard(int id) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir card?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await DatabaseService.excluirCard(id);
      _carregarCards();
    }
  }

  // -------------------------------------------------------
  // VER CARD (frente/verso com toque)
  // -------------------------------------------------------
  void _abrirCard(Map<String, dynamic> card) {
    showDialog(
      context: context,
      builder: (_) => _CardViewDialog(card: card),
    );
  }

  // -------------------------------------------------------
  // ABRIR REVISÃO
  // -------------------------------------------------------
  void _abrirRevisao() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewPage(
          deckId: widget.deckId,
          deckNome: widget.deckNome,
        ),
      ),
    );
  }

  // -------------------------------------------------------
  // BUILD
  // -------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deckNome),
        actions: [
          // Botão Revisar Deck na barra superior
          TextButton.icon(
            onPressed: _cards.isEmpty ? null : _abrirRevisao,
            icon: const Icon(Icons.play_arrow, color: Colors.white),
            label: const Text(
              'Revisar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirDialogCriar,
        child: const Icon(Icons.add),
      ),
      body: _cards.isEmpty
          ? const Center(
              child: Text(
                'Nenhum card ainda.\nToque em + para adicionar.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _cards.length,
              itemBuilder: (context, index) {
                final card = _cards[index];
                return ListTile(
                  title: Text(card['frente'] as String),
                  subtitle: Text(card['verso'] as String),
                  onTap: () => _abrirCard(card),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Botão editar
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _abrirDialogEditar(card),
                        tooltip: 'Editar',
                      ),
                      // Botão excluir
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _excluirCard(card['id'] as int),
                        tooltip: 'Excluir',
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// -------------------------------------------------------
// DIALOG DE VISUALIZAÇÃO DO CARD (toque para virar)
// -------------------------------------------------------
class _CardViewDialog extends StatefulWidget {
  final Map<String, dynamic> card;

  const _CardViewDialog({required this.card});

  @override
  State<_CardViewDialog> createState() => _CardViewDialogState();
}

class _CardViewDialogState extends State<_CardViewDialog> {
  bool _mostrandoVerso = false;

  @override
  Widget build(BuildContext context) {
    final frente = widget.card['frente'] as String;
    final verso = widget.card['verso'] as String;
    final exemplo = widget.card['exemplo'] as String? ?? '';

    return AlertDialog(
      content: GestureDetector(
        onTap: () {
          setState(() {
            _mostrandoVerso = !_mostrandoVerso;
          });
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _mostrandoVerso
              ? Column(
                  key: const ValueKey('verso'),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      verso,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (exemplo.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const Text(
                        'Exemplo:',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exemplo,
                        style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                )
              : SizedBox(
                  key: const ValueKey('frente'),
                  width: double.infinity,
                  child: Text(
                    frente,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
        ),
      ),
      contentPadding: const EdgeInsets.all(24),
      actions: [
        Text(
          _mostrandoVerso ? 'Toque para ver a frente' : 'Toque para ver o verso',
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}