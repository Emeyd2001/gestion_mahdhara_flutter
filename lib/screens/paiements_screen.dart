// import 'package:flutter/material.dart';
// import '../services/api_service.dart';
//
// class PaiementsScreen extends StatelessWidget {
//   final int parentId;
//   const PaiementsScreen({super.key, required this.parentId});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Paiements')),
//       body: FutureBuilder<List<dynamic>>(
//         future: ApiService.getSadaqas(parentId),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           return ListView(
//             children: snapshot.data!.map((s) {
//               return ListTile(
//                 title: Text("${s['montant']} MRU"),
//                 subtitle: Text(s['statut']),
//               );
//             }).toList(),
//           );
//         },
//       ),
//     );
//   }
// }
