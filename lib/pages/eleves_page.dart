// import 'package:flutter/material.dart';
// import '../models/eleve.dart';
// import '../models/progression.dart';
// import '../services/api_service.dart';
//
// class ElevesPage extends StatefulWidget {
//   final int parentId;
//   const ElevesPage({Key? key, required this.parentId,}) : super(key: key);
//
//   @override
//   State<ElevesPage> createState() => _ElevesPageState();
// }
//
// class _ElevesPageState extends State<ElevesPage> {
//   List<Eleve> _eleves = [];
//   bool _isLoading = true;
//   String? _error;
//
//   int? get parentId => null;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadEleves();
//   }
//
//   Future<void> _loadEleves() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//
//     try {
//       final response = await ApiService.getEleves(widget.parentId);
//       setState(() {
//         _eleves = response;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Liste des Élèves'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: _buildBody(),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _loadEleves,
//         backgroundColor: Colors.green[700],
//         child: const Icon(Icons.refresh),
//       ),
//     );
//   }
//
//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(),
//       );
//     }
//
//     if (_error != null) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
//             const SizedBox(height: 16),
//             Text(
//               'Erreur: $_error',
//               textAlign: TextAlign.center,
//               style: const TextStyle(color: Colors.red),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: _loadEleves,
//               child: const Text('Réessayer'),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (_eleves.isEmpty) {
//       return const Center(
//         child: Text('Aucun élève trouvé'),
//       );
//     }
//
//     return ListView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: _eleves.length,
//       itemBuilder: (context, index) {
//         return _buildEleveCard(_eleves[index]);
//       },
//     );
//   }
//
//   Widget _buildEleveCard(Eleve eleve) {
//     return Card(
//       elevation: 3,
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: InkWell(
//         onTap: () => _showEleveDetails(eleve),
//         borderRadius: BorderRadius.circular(12),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   CircleAvatar(
//                     radius: 30,
//                     backgroundColor: Colors.green[700],
//                     child: Text(
//                       '${eleve.prenom[0]}${eleve.nom[0]}',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           '${eleve.prenom} ${eleve.nom}',
//                           style: const TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Mahdhara: ${eleve.mahadaraNom}',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                         if (eleve.parentNom!.isNotEmpty)
//                           Text(
//                             'Parent: ${eleve.parentNom}',
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.grey[600],
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                   Column(
//                     children: [
//                       Text(
//                         '${eleve.pourcentageTotal?.toStringAsFixed(0)}%',
//                         style: TextStyle(
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.green[700],
//                         ),
//                       ),
//                       const Text(
//                         'Progression',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               LinearProgressIndicator(
//                 value: eleve.pourcentageTotal! / 100,
//                 backgroundColor: Colors.grey[200],
//                 valueColor: AlwaysStoppedAnimation<Color>(Colors.green[700]!),
//                 minHeight: 8,
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               const SizedBox(height: 12),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _buildInfoChip(
//                     Icons.cake,
//                     eleve.dateNaissance,
//                     Colors.blue,
//                   ),
//                   _buildInfoChip(
//                     Icons.calendar_today,
//                     'Inscrit: ${eleve.dateInscription}',
//                     Colors.orange,
//                   ),
//                 ],
//               ),
//               if (eleve.progressions!.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//                 const Divider(),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Progressions récentes (${eleve.progressions?.length})',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 ...?eleve.progressions?.map((prog) => _buildProgressionItem(prog as Progression)),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoChip(IconData icon, String label, Color color) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(icon, size: 16, color: color),
//         const SizedBox(width: 4),
//         Text(
//           label,
//           style: const TextStyle(fontSize: 12),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildProgressionItem(Progression prog) {
//     Color statutColor;
//     switch (prog.statut) {
//       case 'revise':
//         statutColor = Colors.green;
//         break;
//       case 'en_cours':
//         statutColor = Colors.orange;
//         break;
//       default:
//         statutColor = Colors.grey;
//     }
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   prog.sourate.nomFrancais,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                   ),
//                 ),
//                 Text(
//                   prog.sourate.nomArabe,
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.grey[600],
//                   ),
//                   textDirection: TextDirection.rtl,
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   'Note: ${prog.notes}',
//                   style: const TextStyle(fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: statutColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: statutColor),
//                 ),
//                 child: Text(
//                   prog.statut.toUpperCase(),
//                   style: TextStyle(
//                     color: statutColor,
//                     fontSize: 10,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 '${prog.pourcentageMemorisation}%',
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.green[700],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showEleveDetails(Eleve eleve) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) => DraggableScrollableSheet(
//         initialChildSize: 0.7,
//         minChildSize: 0.5,
//         maxChildSize: 0.95,
//         expand: false,
//         builder: (context, scrollController) => SingleChildScrollView(
//           controller: scrollController,
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Center(
//                   child: Container(
//                     width: 40,
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: Colors.grey[300],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Text(
//                   '${eleve.prenom} ${eleve.nom}',
//                   style: const TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 _buildDetailRow('Mahadara', eleve.mahadaraNom),
//                 _buildDetailRow('Parent', eleve.parentNom),
//                 _buildDetailRow('Date de naissance', eleve.dateNaissance),
//                 _buildDetailRow('Date d\'inscription', eleve.dateInscription),
//                 _buildDetailRow('Progression totale', '${eleve.pourcentageTotal}%'),
//                 const SizedBox(height: 20),
//                 if (eleve.progressions!.isNotEmpty) ...[
//                   const Text(
//                     'Détails des progressions',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   ...?eleve.progressions?.map((prog) => _buildProgressionItem(prog as Progression)),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 150,
//             child: Text(
//               '$label:',
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 14,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value.isEmpty ? 'Non défini' : value,
//               style: const TextStyle(fontSize: 14),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }