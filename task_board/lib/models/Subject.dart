import 'package:task_board/models/Task.dart';

class Subject {
  final String name;    // Nom de la matière (ne change pas → final)
  final String code;   // Emoji représentant la matière (ne change pas → final)

  List<Task> tasks;   // Liste des tâches associées à la matière (peut changer)
  Subject({required this.name,
   required this.code,
    required this.tasks,});

     // Getter pratique : nombre de tâches terminées
  // Un getter = une propriété calculée automatiquement

int get completedCount => tasks.where((task) => task.isDone).length;

 // Getter : pourcentage de complétion (entre 0.0 et 1.0)
  double get completionRatio {
    if (tasks.isEmpty) return 0.0;
    return completedCount / tasks.length;
  }
}

// ============================================================
// DONNÉES DE DÉMO
// On crée une liste de matières préremplies pour le live coding.
// Dans une vraie app, ces données viendraient d'une API ou d'une BDD.
// ============================================================

List<Subject> getSampleSubjects() {
  return [
    Subject(
      name: 'Flutter',
      code: '📱',
      tasks: [
        Task(title: 'Réviser les StatefulWidgets', isDone: true),
        Task(title: 'Pratiquer la navigation'),
        Task(title: 'Comprendre setState'),
      ],
    ),
    Subject(
      name: 'Algorithmique',
      code: 'alg',
      tasks: [
        Task(title: 'Réviser la complexité O(n)', isDone: true),
        Task(title: 'Exercices tri rapide', isDone: true),
      ],
    ),
    Subject(
      name: 'Base de données',
      code: '💻',
      tasks: [
        Task(title: 'TP SQL jointures', isDone: true),
        Task(title: 'Modèle entité-association'),
        Task(title: 'Révisions examen final'),
      ],
    ), Subject(
      name: 'Réseaux',
      code: '🌐',
      tasks: [
        Task(title: 'Comprendre le modèle OSI', isDone: true),
        Task(title: 'Exercices TCP/IP'),
      ],
    ),
  ];
}