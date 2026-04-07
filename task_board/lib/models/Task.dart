// ============================================================
// MODÈLES DE DONNÉES
// C'est ici qu'on définit la structure de nos données.
// En Flutter/Dart, on utilise des classes pour modéliser les objets.
// ============================================================

// Modèle d'une tâche individuelle

class Task {
  String title; // Le titre de la tâche
  bool isDone;  // Est-ce que la tâche est terminée ?

Task({required this.title,
 this.isDone = false});

}