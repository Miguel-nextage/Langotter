import 'package:flutter/material.dart';
import '../theme.dart';
import '../database.dart';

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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarCards();
  }

  Future<void> _carregarCards() async {
    final cards = await DatabaseService.listarCards(widget.deckId);
    if (!mounted) return; // FIX 1
    setState(() {
      _cards = cards;
      _isLoading = false;
    });
  }

  void _abrirDialogCriar() {
    final frenteCtrl = TextEditingController();
    final versoCtrl = TextEditingController();
    final exemploCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text(
          'Novo Card',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: frenteCtrl,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Frente',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: versoCtrl,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Verso',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: exemploCtrl,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Exemplo',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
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

  void _abrirDialogEditar(Map<String, dynamic> card) {
    final frenteCtrl = TextEditingController(text: card['frente'] as String);
    final versoCtrl = TextEditingController(text: card['verso'] as String);
    final exemploCtrl = TextEditingController(text: card['exemplo'] as String? ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text(
          'Editar Card',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: frenteCtrl,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Frente',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: versoCtrl,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Verso',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: exemploCtrl,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Exemplo',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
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

  Future<void> _excluirCard(int id) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text(
          'Excluir card?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Esta ação não pode ser desfeita.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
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

  void _abrirEstudo() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _CardStudyPage(
          cards: _cards,
          deckName: widget.deckNome,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.cardBg,
        title: Text(widget.deckNome),
        elevation: 0,
      ),
      floatingActionButton: _cards.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: AppColors.primaryPurple,
              onPressed: _abrirEstudo,
              child: const Icon(Icons.play_arrow),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cards.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.library_books_outlined, size: 80, color: AppColors.textSecondary),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhum card ainda',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FloatingActionButton.extended(
                        onPressed: _abrirDialogCriar,
                        backgroundColor: AppColors.primaryPurple,
                        icon: const Icon(Icons.add),
                        label: const Text('Adicionar Card'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _cards.length,
                  itemBuilder: (context, index) {
                    final card = _cards[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primaryPurple.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card['frente'] as String,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              card['verso'] as String,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if ((card['exemplo'] as String?)?.isNotEmpty == true) ...[  // FIX 2
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.darkBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Exemplo: ${card['exemplo']}',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  color: AppColors.primaryPurple,
                                  onPressed: () => _abrirDialogEditar(card),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  color: AppColors.error,
                                  onPressed: () => _excluirCard(card['id'] as int),
                                ),
                              ],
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

// ========================================
// PÁGINA DE ESTUDO/REVISÃO
// ========================================
class _CardStudyPage extends StatefulWidget {
  final List<Map<String, dynamic>> cards;
  final String deckName;

  const _CardStudyPage({
    required this.cards,
    required this.deckName,
  });

  @override
  State<_CardStudyPage> createState() => _CardStudyPageState();
}

class _CardStudyPageState extends State<_CardStudyPage> {
  late PageController _pageController;
  int _currentIndex = 0;
  bool _showingBack = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _marcarDificuldade(String dificuldade) async {
    final card = widget.cards[_currentIndex];
    if (dificuldade == 'facil') {
      await DatabaseService.marcarFacil(card['id']);
    } else if (dificuldade == 'medio') {
      await DatabaseService.marcarMedio(card['id']);
    } else if (dificuldade == 'dificil') {
      await DatabaseService.marcarDificil(card['id']);
    }

    if (!mounted) return; // FIX 3

    if (_currentIndex < widget.cards.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.cardBg,
        title: const Text('Langotter'),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress indicator
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_currentIndex + 1}/${widget.cards.length}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / widget.cards.length,
                    minHeight: 4,
                    backgroundColor: AppColors.cardBg,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
                  ),
                ),
              ],
            ),
          ),

          // Card PageView
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                  _showingBack = false;
                });
              },
              itemCount: widget.cards.length,
              itemBuilder: (context, index) {
                final card = widget.cards[index];
                return _buildCardWidget(card);
              },
            ),
          ),

          // Difficulty buttons
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDifficultyButton(
                      'Fácil',
                      AppColors.success,
                      () => _marcarDificuldade('facil'),
                    ),
                    _buildDifficultyButton(
                      'Médio',
                      AppColors.warning,
                      () => _marcarDificuldade('medio'),
                    ),
                    _buildDifficultyButton(
                      'Difícil',
                      AppColors.error,
                      () => _marcarDificuldade('dificil'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardWidget(Map<String, dynamic> card) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _showingBack = !_showingBack;
          });
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Container(
            key: ValueKey(_showingBack),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primaryPurple.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_showingBack) ...[
                  Text(
                    'Resposta',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    card['verso'] as String,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if ((card['exemplo'] as String?)?.isNotEmpty == true) ...[  // FIX 4
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Text(
                            'Exemplo -',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            card['exemplo'] as String,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ] else ...[
                  Text(
                    card['frente'] as String,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.primaryPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                const SizedBox(height: 40),
                Text(
                  _showingBack ? 'Toque para ver a pergunta' : 'Toque para ver a resposta',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(20),
          color: AppColors.darkBg,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}