import 'package:flutter/material.dart';
import 'package:task_board/Vue/TaskScreen.dart';
import 'package:task_board/models/Subject.dart';

// ============================================================
// ÉCRAN D'ACCUEIL — HomeScreen
//
// QUESTION À POSER AUX ÉTUDIANTS :
// "Pourquoi HomeScreen est un StatefulWidget et pas StatelessWidget ?"
// Réponse attendue : parce qu'on va modifier la liste des matières
// (ajout, suppression) et que l'UI doit se reconstruire en conséquence.
// ============================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Notre liste de matières — initialisée avec des données de démo
  List<Subject> subjects = getSampleSubjects();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Mes Matières',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        // Badge indiquant le nombre total de matières
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${subjects.length}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
            ),
          ),
        ],
      ),

      // Corps : liste de matières
      body: subjects.isEmpty
          // Si la liste est vide, on affiche un message
          ? _buildEmptyState()
          // Sinon, on affiche la liste
          : _buildSubjectList(),

      // Bouton pour ajouter une matière
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSubjectDialog,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter une matière'),
      ),
    );
  }

  // ============================================================
  // WIDGET : Liste des matières
  // ListView.builder est plus performant que ListView classique
  // car il ne construit que les éléments visibles à l'écran.
  // ============================================================
  Widget _buildSubjectList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: subjects.length,
      // itemBuilder est appelé pour chaque élément de la liste
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return _SubjectCard(
          subject: subject,
          onTap: () => _navigateToTasks(subject),
          onDelete: () => _deleteSubject(index),
        );
      },
    );
  }

  // État vide : affiché quand il n'y a aucune matière
  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('📭', style: TextStyle(fontSize: 64)),
          SizedBox(height: 16),
          Text(
            'Aucune matière pour l\'instant',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Appuie sur le bouton + pour commencer',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NAVIGATION vers l'écran des tâches
  //
  // POINT PÉDAGOGIQUE : Navigator.push ajoute un écran sur la pile.
  // On utilise 'await' pour attendre le retour de l'écran
  // et rafraîchir l'UI ensuite (les tâches ont pu changer).
  // ============================================================
  Future<void> _navigateToTasks(Subject subject) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskScreen(subject: subject),
      ),
    );
    // Quand on revient de TaskScreen, on force le rafraîchissement
    // pour mettre à jour les compteurs de tâches
    setState(() {});
  }

  // Suppression d'une matière avec confirmation
  void _deleteSubject(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la matière ?'),
        content: Text(
          'Supprimer "${subjects[index].name}" et toutes ses tâches ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Annuler
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // setState dit à Flutter : "reconstruis le widget"
              setState(() {
                subjects.removeAt(index);
              });
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DIALOG : Ajout d'une matière
  //
  // POINT PÉDAGOGIQUE : showDialog retourne un Future.
  // On utilise un TextEditingController pour récupérer
  // la valeur saisie dans le champ texte.
  // ============================================================
  void _showAddSubjectDialog() {
    final nameController = TextEditingController();
    String selectedCode = '📖'; // Emoji par défaut

    // Liste d'emojis disponibles pour choisir
    final codeemojis = ['📖', '💻', '🧮', '🔬', '🌍', '🎨', '📐', '🧠', '🗄️', '🌐'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        // StatefulBuilder permet d'avoir un setState local dans le Dialog
        // QUESTION : Pourquoi on ne peut pas utiliser le setState de HomeScreen ici ?
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nouvelle matière'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Champ de saisie du nom
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom de la matière',
                  hintText: 'Ex: Intelligence Artificielle',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),

              // Sélecteur d'emoji
              const Text('Choisi un emoji ou code:'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                // CORRECTION 1 : .toList() pour convertir l'Iterable en List<Widget>
                children: codeemojis.map((code) {
                  return GestureDetector(
                    onTap: () {
                      setDialogState(() => selectedCode = code);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: code == selectedCode
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(code, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                }).toList(), // ← CORRECTION 1 : .toList() obligatoire ici
              ),
              // CORRECTION 2 : fermeture propre de Wrap, Column et content
            ],
          ),
          // CORRECTION 3 : actions est un paramètre de AlertDialog,
          // pas un enfant de Column — il était mal placé avant
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return; // Validation basique

                // Ajout de la nouvelle matière
                setState(() {
                  subjects.add(Subject(
                    name: name,
                    code: selectedCode,
                    tasks: [], // On démarre avec une liste vide
                  ));
                });
                Navigator.pop(context);
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// WIDGET : Carte d'une matière
//
// On extrait ce widget dans une classe séparée pour :
// 1. Garder le code lisible et organisé
// 2. Montrer la notion de widget réutilisable
// 3. C'est une bonne pratique Flutter
// ============================================================
class _SubjectCard extends StatelessWidget {
  final Subject subject;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SubjectCard({
    required this.subject,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ligne du haut : emoji/code + nom + bouton supprimer
              Row(
                children: [
                  Text(subject.code, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      subject.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: onDelete,
                    tooltip: 'Supprimer',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Infos sur les tâches
              Row(
                children: [
                  Icon(Icons.task_alt, size: 16, color: colorScheme.primary),
                  const SizedBox(width: 4),
                  Text(
                    '${subject.completedCount}/${subject.tasks.length} tâches',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Barre de progression
              // QUESTION : Que se passe-t-il si tasks est vide ?
              // → completionRatio retourne 0.0 (géré dans le modèle)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: subject.completionRatio,
                  minHeight: 6,
                  backgroundColor: colorScheme.primaryContainer,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    subject.completionRatio == 1.0
                        ? Colors.green
                        : colorScheme.primary,
                  ),
                ),
              ),

              // Message si toutes les tâches sont faites
              if (subject.completionRatio == 1.0 && subject.tasks.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Tout est fait ! 🎉',
                        style: TextStyle(color: Colors.green, fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}