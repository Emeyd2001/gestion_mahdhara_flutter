// import 'package:flutter/material.dart';
// import 'package:mahadara_app/pages/eleve_form_page.dart';
// import 'package:mahadara_app/pages/eleves_list_page.dart';
// import '../services/api_service.dart';
// import 'eleves_list_screen.dart';
// import 'messages_screen.dart';
// // import 'profil_screen.dart';
// import 'paiements_screen.dart'; // صفحة المدفوعات
//
// class DashboardScreen extends StatefulWidget {
//   final int parentId;
//   const DashboardScreen({super.key, required this.parentId});
//
//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }
//
// class _DashboardScreenState extends State<DashboardScreen> {
//   late Future<Map<String, dynamic>> stats;
//   int _currentIndex = 0;
//
//   int  parentId =1;
//   int mahadaraId= 1;
//
//   @override
//   void initState() {
//     super.initState();
//     stats = ApiService.getDashboardStats(widget.parentId);
//   }
//
//   void _onTabTapped(int index) {
//     setState(() {
//       _currentIndex = index;
//     });
//
//     // التنقل بين الصفحات
//     switch (index) {
//       case 1:
//         Navigator.push(context,
//             MaterialPageRoute(builder: (_) => MessagesScreen(parentId: widget.parentId)));
//         break;
//       case 2:
//         Navigator.push(context,
//             MaterialPageRoute(builder: (_) => PaiementsScreen(parentId: widget.parentId)));
//         break;
//       // case 3:
//       //   Navigator.push(context,
//       //       MaterialPageRoute(builder: (_) => ProfilScreen(parentId: widget.parentId)));
//       //   break;
//       case 4:
//       // Déconnexion
//         Navigator.popUntil(context, (route) => route.isFirst);
//         break;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Dashboard')),
//       body: FutureBuilder<Map<String, dynamic>>(
//         future: stats,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Erreur: ${snapshot.error}'));
//           } else if (!snapshot.hasData || snapshot.data == null) {
//             return const Center(child: Text('Aucune donnée'));
//           }
//
//           final data = snapshot.data!;
//
//           final totalEleves = data['total_eleves'] ?? 0;
//           final sadaqasPayees = data['sadaqas_payees'] ?? 0.0;
//           final enAttente = data['sadaqas_en_attente'] ?? 0.0;
//           final progressionMoyenne = data['progression_moyenne'] ?? 0.0;
//
//           return Padding(
//             padding: const EdgeInsets.all(8),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 Card(
//                   child: ListTile(
//                     leading: const Icon(Icons.school, color: Colors.green),
//                     title: const Text("Eleves"),
//                     subtitle: Text("$totalEleves"),
//                   ),
//                 ),
//                 Card(
//                   child: ListTile(
//                     leading: const Icon(Icons.attach_money, color: Colors.green),
//                     title: const Text("Sadaqas payées"),
//                     subtitle: Text("$sadaqasPayees MRU"),
//                   ),
//                 ),
//                 Card(
//                   child: ListTile(
//                     leading: const Icon(Icons.hourglass_empty, color: Colors.green),
//                     title: const Text("En attente"),
//                     subtitle: Text("$enAttente MRU"),
//                   ),
//                 ),
//                 Card(
//                   child: ListTile(
//                     leading: const Icon(Icons.show_chart, color: Colors.green),
//                     title: const Text("Progression moyenne"),
//                     subtitle: Text("$progressionMoyenne%"),
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const ElevesListPage(),
//                       ),
//                     );
//                   },
//                   child: const Text("Voir la liste des élèves"),
//                 ),
//
//                 const SizedBox(height: 2),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.pushNamed(context, '/Ajouter Élève',
//                       arguments: MaterialPageRoute(
//                         builder: (_) => EleveFormPage(parentId: parentId, mahadaraId: mahadaraId),
//                       ),
//                     );
//                   },
//                   child: const Text("Ajouter un èlève"),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: _onTabTapped,
//         type: BottomNavigationBarType.fixed,
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: "Accueil"),
//           BottomNavigationBarItem(icon: Icon(Icons.message), label: "Messages"),
//           BottomNavigationBarItem(icon: Icon(Icons.payment), label: "Paiements"),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
//           BottomNavigationBarItem(
//            icon: Icon(Icons.logout),
//            label: "Déconnexion",
//         )
//         ],
//       ),
//     );
//   }
// }
