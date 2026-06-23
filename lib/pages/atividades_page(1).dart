import 'package:flutter/material.dart';

class AtividadesPage extends StatefulWidget {
  const AtividadesPage({super.key});

  @override
  State<AtividadesPage> createState() => _AtividadesPageState();
}

class _AtividadesPageState extends State<AtividadesPage> {
  final traducaoController = TextEditingController();
  final vocabController = TextEditingController();

  String resultado1 = "";
  String resultado2 = "";

  void corrigirTraducao() {
    if (traducaoController.text.trim().toLowerCase() ==
        "obrigado") {
      resultado1 = "Correto! +10 XP";
    } else {
      resultado1 = "Resposta incorreta";
    }

    setState(() {});
  }

  void corrigirVocabulario() {
    if (vocabController.text.trim().toLowerCase() ==
        "gato") {
      resultado2 = "Correto! +10 XP";
    } else {
      resultado2 = "Resposta incorreta";
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Atividades"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            const Text(
              "Atividade 1 - Tradução",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "ありがとう",
              style: TextStyle(fontSize: 28),
            ),

            TextField(
              controller: traducaoController,
              decoration: const InputDecoration(
                labelText: "Digite a tradução",
              ),
            ),

            ElevatedButton(
              onPressed: corrigirTraducao,
              child: const Text("Verificar"),
            ),

            Text(resultado1),

            const Divider(height: 50),

            const Text(
              "Atividade 2 - Vocabulário",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "猫",
              style: TextStyle(fontSize: 28),
            ),

            TextField(
              controller: vocabController,
              decoration: const InputDecoration(
                labelText: "O que significa?",
              ),
            ),

            ElevatedButton(
              onPressed: corrigirVocabulario,
              child: const Text("Verificar"),
            ),

            Text(resultado2),
          ],
        ),
      ),
    );
  }
}