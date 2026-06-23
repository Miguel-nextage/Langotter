import 'package:flutter/material.dart';
import '../database.dart';

class ReviewPage extends StatefulWidget {
  final int deckId;
  final String deckNome;

  const ReviewPage({
    super.key,
    required this.deckId,
    required this.deckNome,
  });

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  List<Map<String, dynamic>> _fila = [];
  int _indice = 0;
  bool _mostrandoVerso = false;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarFila();
  }

  Future<void> _carregarFila() async {
    final fila = await DatabaseService.obterFilaRevisao(widget.deckId);
    setState(() {
      _fila = fila;
      _indice = 0;
      _mostrandoVerso = false;
      _carregando = false;
    });
  }

  void _virarCard() {
    setState(() {
      _mostrandoVerso = !_mostrandoVerso;
    });
  }

  Future<void> _responder(String dificuldade) async {
    final card = _fila[_indice];
    final id = card['id'] as int;

    if (dificuldade == 'facil') {
      await DatabaseService.marcarFacil(id);
    } else if (dificuldade == 'medio') {
      await DatabaseService.marcarMedio(id);
    } else {
      await DatabaseService.marcarDificil(id);
    }

    setState(() {
      _indice++;
      _mostrandoVerso = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return Scaffold(
        appBar: AppBar(title: Text('Revisão — ${widget.deckNome}')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Fila vazia ou revisão concluída
    if (_fila.isEmpty || _indice >= _fila.length) {
      return Scaffold(
        appBar: AppBar(title: Text('Revisão — ${widget.deckNome}')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 64, color: Colors.green),
              const SizedBox(height: 16),
              const Text(
                'Revisão concluída!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Voltar'),
              ),
            ],
          ),
        ),
      );
    }

    final card = _fila[_indice];
    final frente = card['frente'] as String;
    final verso = card['verso'] as String;
    final exemplo = card['exemplo'] as String? ?? '';
    final total = _fila.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Revisão — ${widget.deckNome}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progresso
            Text(
              'Card ${_indice + 1} de $total',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (_indice + 1) / total,
              minHeight: 6,
            ),
            const SizedBox(height: 24),

            // Card clicável
            Expanded(
              child: GestureDetector(
                onTap: _virarCard,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _mostrandoVerso
                      ? _buildVerso(verso, exemplo)
                      : _buildFrente(frente),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Instrução antes de virar
            if (!_mostrandoVerso)
              const Text(
                'Toque no card para ver a resposta',
                style: TextStyle(color: Colors.grey),
              ),

            // Botões Anki (só aparecem depois de virar)
            if (_mostrandoVerso) ...[
              const Text(
                'Como foi?',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _responder('facil'),
                      child: const Text('Fácil'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _responder('medio'),
                      child: const Text('Médio'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _responder('dificil'),
                      child: const Text('Difícil'),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildFrente(String frente) {
    return Container(
      key: const ValueKey('frente'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.blue.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          frente,
          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildVerso(String verso, String exemplo) {
    return Container(
      key: const ValueKey('verso'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                verso,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (exemplo.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Exemplo:',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  exemplo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}