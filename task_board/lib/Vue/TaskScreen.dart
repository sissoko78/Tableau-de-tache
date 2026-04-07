import 'package:flutter/material.dart';
import 'package:task_board/models/Task.dart';
import 'package:task_board/models/Subject.dart';

// ============================================================
// ÉCRAN DES TÂCHES — TaskScreen
//
// Cet écran reçoit un objet Subject en paramètre.
// Il affiche et gère les tâches de cette matière.
//
// POINT PÉDAGOGIQUE : On passe des données entre écrans
// via le constructeur. C'est la technique de base avant
// d'utiliser un vrai state management (Provider, Riverpod...).
// ============================================================
class TaskScreen extends StatefulWidget {
  // La matière dont on affiche les tâches
  final Subject subject;

  const TaskScreen({super.key, required this.subject});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  // On accède à la matière via widget.subject
  // 'widget' permet d'accéder aux propriétés du StatefulWidget parent

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tasks = widget.subject.tasks;

    return Scaffold(
      backgroundColor: colorScheme.surface,

      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        title: Text(
          '${widget.subject.code} ${widget.subject.name}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        // Bouton retour automatique via le Navigator
      ),

      body: Column(
        children: [
          // Bandeau de progression en haut
          _buildProgressBanner(context),

          // Liste des tâches
          Expanded(
            child: tasks.isEmpty
                ? _buildEmptyState()
                : _buildTaskList(tasks),
          ),
        ],
      ),

      // Bouton pour ajouter une tâche
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  // ============================================================
  // Bandeau de progression
  // ============================================================
  Widget _buildProgressBanner(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final subject = widget.subject;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: colorScheme.primaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${subject.completedCount} sur ${subject.tasks.length} tâches complétées',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: subject.completionRatio,
              minHeight: 10,
              backgroundColor: colorScheme.surface,
              valueColor: AlwaysStoppedAnimation<Color>(
                subject.completionRatio == 1.0 ? Colors.green : colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Liste des tâches
  //
  // POINT PÉDAGOGIQUE :
  // On utilise ListView.builder pour la performance.
  // Chaque tâche est une ListTile avec un Checkbox.
  // ============================================================
  Widget _buildTaskList(List<Task> tasks) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      // onReorder : permet de réordonner les tâches par drag & drop
      // C'est un bonus pour montrer les capacités de Flutter
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex--;
          final task = tasks.removeAt(oldIndex);
          tasks.insert(newIndex, task);
        });
      },
      itemBuilder: (context, index) {
        final task = tasks[index];
        // Key obligatoire pour ReorderableListView
        return _TaskTile(
          key: ValueKey(task),
          task: task,
          onToggle: () => _toggleTask(index),
          onDelete: () => _deleteTask(index),
          onEdit: () => _showEditTaskDialog(index),
        );
      },
    );
  }

  // État vide
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('✅', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Aucune tâche pour l\'instant',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Appuie sur + pour ajouter une tâche',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          // Bouton bonus : ajouter rapidement une démo de tâches
          OutlinedButton.icon(
            onPressed: _addSampleTasks,
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Ajouter des tâches exemple'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACTIONS SUR LES TÂCHES
  // ============================================================

  // Cocher / décocher une tâche
  // C'est ici qu'on peut introduire le BUG VOLONTAIRE :
  // essaie d'enlever le setState et observe ce qui se passe !
  void _toggleTask(int index) {
    setState(() {
      // ⚠️ BUG VOLONTAIRE POSSIBLE : enlever setState et voir la réaction
      widget.subject.tasks[index].isDone = !widget.subject.tasks[index].isDone;
    });
  }

  // Supprimer une tâche
  void _deleteTask(int index) {
    final taskTitle = widget.subject.tasks[index].title;
    setState(() {
      widget.subject.tasks.removeAt(index);
    });
    // SnackBar : feedback visuel après suppression
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$taskTitle" supprimée'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () {
            // TODO (défi pour les étudiants) : implémenter l'annulation
          },
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ============================================================
  // DIALOG : Ajout d'une tâche
  //
  // On réutilise le même pattern que pour l'ajout de matière.
  // ============================================================
  void _showAddTaskDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle tâche'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Titre de la tâche',
            hintText: 'Ex: Finir le TP navigation',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          // Permet de valider avec le clavier "Entrée"
          onSubmitted: (_) => _addTask(controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => _addTask(controller.text),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _addTask(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      widget.subject.tasks.add(Task(title: trimmed));
    });
    Navigator.pop(context);
  }

  // Dialog pour modifier une tâche existante
  void _showEditTaskDialog(int index) {
    final controller = TextEditingController(
      text: widget.subject.tasks[index].title,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la tâche'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final trimmed = controller.text.trim();
              if (trimmed.isEmpty) return;
              setState(() {
                widget.subject.tasks[index].title = trimmed;
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  // Ajoute des tâches exemple (bouton démo)
  void _addSampleTasks() {
    setState(() {
      widget.subject.tasks.addAll([
        Task(title: 'Lire le cours du chapitre 1'),
        Task(title: 'Faire les exercices p.42'),
        Task(title: 'Réviser pour l\'examen'),
      ]);
    });
  }
}

// ============================================================
// WIDGET : Tuile d'une tâche
//
// Encore une fois, on extrait ce widget pour garder le code
// propre et montrer la notion de composition de widgets.
// ============================================================
class _TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: task.isDone ? 0 : 2,
      color: task.isDone
          ? Colors.grey[100]
          : Theme.of(context).colorScheme.surface,
      child: ListTile(
        // Checkbox à gauche
        leading: Checkbox(
          value: task.isDone,
          onChanged: (_) => onToggle(),
          activeColor: Colors.green,
        ),

        // Titre de la tâche
        title: Text(
          task.title,
          style: TextStyle(
            // Texte barré si la tâche est faite
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone ? Colors.grey : null,
            fontWeight: task.isDone ? FontWeight.normal : FontWeight.w500,
          ),
        ),

        // Actions : modifier + supprimer
        trailing: Row(
          mainAxisSize: MainAxisSize.min, // Important pour Row dans ListTile
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: onEdit,
              color: Colors.blue[300],
              tooltip: 'Modifier',
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: onDelete,
              color: Colors.red[300],
              tooltip: 'Supprimer',
            ),
          ],
        ),
      ),
    );
  }
}