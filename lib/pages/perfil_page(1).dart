import 'package:flutter/material.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Perfil"),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 50),
            ),

            SizedBox(height: 20),

            Text(
              "Administrador",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 20),

            ListTile(
              title: Text("Idioma Nativo"),
              subtitle: Text("Português"),
            ),

            ListTile(
              title: Text("Idioma em Estudo"),
              subtitle: Text("Japonês"),
            ),

            ListTile(
              title: Text("Nível"),
              subtitle: Text("1"),
            ),

            ListTile(
              title: Text("XP"),
              subtitle: Text("50 XP"),
            ),
          ],
        ),
      ),
    );
  }
}