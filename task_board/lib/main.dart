import 'package:flutter/material.dart';
import 'package:task_board/Vue/Home%20screen.dart';

void main() {
  runApp(const TaskBoardApp());
}

//Point d'entrée de l'application
// TaskBoardApp est un StatelessWidget car la config de l'app ne change pas

class TaskBoardApp extends StatelessWidget {
  const TaskBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Task Board',
      debugShowCheckedModeBanner: false,

      // Thème global de l'application
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF), // Violet principal
          brightness: Brightness.light
      ),
        useMaterial3: true,
        // Personnalisation des composants
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
     
    ),
    //On définit la page d'accueil de l'application
    home: const HomeScreen(),
     );
  }
}