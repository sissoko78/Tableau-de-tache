// ============================================================
// WIDGET : Carte d'une matière
//
// On extrait ce widget dans une classe séparée pour :
// 1. Garder le code lisible et organisé
// 2. Montrer la notion de widget réutilisable
// 3. C'est une bonne pratique Flutter
// ============================================================

import 'package:flutter/material.dart';
import 'package:task_board/models/Subject.dart';

class _SubjectCard  extends StatelessWidget {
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

        shape:  RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child:  InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 // Ligne du haut : emoji + nom + bouton supprimer
                 Row(
                  children: [
                    Text(
                      subject.code, style: const TextStyle(fontSize: 32),
                    ),
                    const SizedBox(width: 12,),
                    Expanded(child: 
                    Text( subject.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,),
                    ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: onDelete,
                      tooltip: 'Supprimer',
                      )
                  ],
                 ),
                 const SizedBox(height: 12),
                  // Infos sur les tâches
                  Row(
                    children: [
                      Icon(Icons.task_alt, size: 16, color: colorScheme.primary,),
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
                    :colorScheme.primary
                  ),
                ),
              ),

               // Message si toutes les tâches sont faites

               if (subject.completionRatio == 1.0 && subject.tasks.isNotEmpty)
               const Padding
               (padding: EdgeInsets.only(top: 8),
               child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size:  16,),
                  SizedBox(width: 4),
                   Text(
                        'Tout est fait ! 🎉',
                        style: TextStyle(color: Colors.green, fontSize: 12),
                      ),
                ],
               ),
               )
              ],
            ),),
        ),
      );
  }
}