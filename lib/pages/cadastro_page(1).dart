import 'package:flutter/material.dart';
import '../database.dart';

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final usuarioController = TextEditingController();
  final senhaController = TextEditingController();

  String mensagem = "";

  Future<void> cadastrar() async {
    if (usuarioController.text.isEmpty ||
        senhaController.text.isEmpty) {
      setState(() {
        mensagem = "Preencha todos os campos";
      });
      return;
    }

    await DatabaseService.criarUsuario(
      usuarioController.text,
      senhaController.text,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Conta criada com sucesso"),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cadastro"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: usuarioController,
              decoration: const InputDecoration(
                labelText: "Usuário",
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: senhaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Senha",
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: cadastrar,
              child: const Text("Cadastrar"),
            ),

            const SizedBox(height: 10),

            Text(mensagem),
          ],
        ),
      ),
    );
  }
}