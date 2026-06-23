import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'theme.dart';
import 'database.dart';
import 'pages/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    try {
      await DatabaseService.database;
    } catch (e) {
      // If database fails to initialize, continue so the UI can show an error
      // instead of a blank screen.
      debugPrint('Database init error: $e');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LangOtter',
      theme: AppTheme.darkTheme,
      home: const LoginPage(),
    );
  }
}