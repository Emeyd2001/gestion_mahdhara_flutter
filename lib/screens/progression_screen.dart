// import 'package:flutter/material.dart';
// import '../services/api_service.dart';
//
// class ProgressionScreen extends StatelessWidget {
//   final int eleveId;
//   const ProgressionScreen({super.key, required this.eleveId, required String eleveNom});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Progression')),
//       body: FutureBuilder<List<dynamic>>(
//         future: ApiService.getProgression(eleveId),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           return ListView.builder(
//             itemCount: snapshot.data!.length,
//             itemBuilder: (context, i) {
//               final p = snapshot.data![i];
//               return ListTile(
//                 title: Text(p['sourate']['nom_francais']),
//                 trailing: Text("${p['pourcentage_memorisation']}%"),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
