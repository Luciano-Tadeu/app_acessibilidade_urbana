import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/occurrence_provider.dart';
import 'theme/app_theme.dart';
import 'views/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => OccurrenceProvider(),
      child: const AcessibilidadeUrbanaApp(),
    ),
  );
}

class AcessibilidadeUrbanaApp extends StatelessWidget {
  const AcessibilidadeUrbanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Acessibilidade Urbana',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light, // Suporta alternar nativamente para ThemeMode.dark ou ThemeMode.system
      home: const HomeScreen(),
    );
  }
}
