// import 'package:flutter/material.dart';
// import '../models/eleve.dart';
// import '../services/api_service.dart';
//
// class ElevesListScreen extends StatelessWidget {
//   final int parentId;
//   const ElevesListScreen({super.key, required this.parentId});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Mes élèves')),
//       body: FutureBuilder<List<Eleve>>(
//         future: ApiService.getEleves(parentId), // ⚡ récupère les élèves pour le parent
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//
//           if (snapshot.hasError) {
//             return Center(child: Text('Erreur: ${snapshot.error}'));
//           }
//
//           if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return const Center(child: Text('Aucun élève trouvé'));
//           }
//
//           final eleves = snapshot.data!;
//
//           // ✅ ListView.builder pour afficher tous les élèves
//           return ListView.builder(
//             itemCount: eleves.length,
//             itemBuilder: (context, index) {
//               final e = eleves[index];
//
//               return Card(
//                 elevation: 6,
//                 margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Nom de l'élève
//                       Text(
//                         '${e.prenom} ${e.nom}',
//                         style: const TextStyle(
//                             fontSize: 18, fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 4),
//                       // Parent et Mahadra
//                       Text('Parent: ${e.parentNom.isEmpty ? "parent" : e.parentNom}'),
//                       Text('Mahadra: ${e.mahadaraNom}'),
//                       const SizedBox(height: 4),
//                       // Progression totale
//                       Text('Progression totale: ${e.pourcentageTotal}%'),
//                       const SizedBox(height: 8),
//
//                       // Liste des progressions si existantes
//                       if (e.progressions.isNotEmpty)
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: e.progressions.map((p) {
//                             return Padding(
//                               padding: const EdgeInsets.symmetric(vertical: 2),
//                               child: Text(
//                                 '${p.sourate.nomFrancais} - ${p.pourcentageMemorisation}% - ${p.statut}',
//                                 style: const TextStyle(fontSize: 14),
//                               ),
//                             );
//                           }).toList(),
//                         ),
//
//                       const SizedBox(height: 8),
//
//                       // Menu actions
//                       Align(
//                         alignment: Alignment.centerRight,
//                         child: PopupMenuButton(
//                           itemBuilder: (_) => const [
//                             PopupMenuItem(
//                               value: 'progression',
//                               child: Text('Progression'),
//                             ),
//                             PopupMenuItem(
//                               value: 'sadaqa',
//                               child: Text('Sadaqa'),
//                             ),
//                             PopupMenuItem(
//                               value: 'paiement',
//                               child: Text('Paiement'),
//                             ),
//                           ],
//                           onSelected: (value) {
//                             if (value == 'progression') {
//                               Navigator.pushNamed(
//                                 context,
//                                 '/progression',
//                                 arguments: e.id,
//                               );
//                             }
//                             // ⚡ tu peux gérer sadaqa et paiement ici
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
