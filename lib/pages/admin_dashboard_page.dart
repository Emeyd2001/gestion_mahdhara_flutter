import 'package:flutter/material.dart';
import 'package:mahadara_app/main.dart';
import 'package:mahadara_app/pages/enseignants_list_page.dart';
import 'package:mahadara_app/pages/messages_list_page.dart';
import 'package:mahadara_app/pages/parents_list_page.dart';
import 'package:mahadara_app/pages/progression_list_page.dart';
import 'package:mahadara_app/pages/sadaqa_list_page.dart';
import '../services/api_service.dart';
import 'eleves_list_page.dart';
import 'frais_list_page.dart';
import 'mahadaras_list_page.dart';
import 'sourates_list_page.dart';
import 'notifications_list_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de Bord'),
        backgroundColor: Colors.green[700],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
            },
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
              ApiService.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const MyApp()),
                    (route) => false,
              );

            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green[700]!,
              Colors.green[50]!,
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // En-tête avec bienvenue
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bienvenue',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gestion Mahdhara',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Card avec statistiques rapides
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildQuickStat(
                              Icons.school,
                              'Élèves',
                              '0',
                              Colors.blue,
                            ),
                            _buildDivider(),
                            _buildQuickStat(
                              Icons.mosque,
                              'Mahdhara',
                              '0',
                              Colors.green,
                            ),
                            _buildDivider(),
                            _buildQuickStat(
                              Icons.people,
                              'Enseignants',
                              '0',
                              Colors.orange,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Grille des modules
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 1.0,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      _buildDashboardCard(
                        context,
                        'Élèves',
                        Icons.school,
                        Colors.blue,
                        'Gérer les élèves',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ElevesListPage(),
                          ),
                        ),
                      ),
                      _buildDashboardCard(
                        context,
                        'Mahdharas',
                        Icons.mosque,
                        Colors.green,
                        'Gérer les mahdharas',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MahadarasListPage(),
                          ),
                        ),
                      ),
                      _buildDashboardCard(
                        context,
                        'Enseignants',
                        Icons.people,
                        Colors.green,
                        'Gérer les enseignants',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EnseignantsListPage(),
                          ),
                        ),
                      ),
                      _buildDashboardCard(
                        context,
                        'Parent',
                        Icons.family_restroom   ,
                        Colors.purpleAccent,
                        'Gérer les enseignants',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ParentsListPage(),
                          ),
                        ),
                      ),
                      _buildDashboardCard(
                        context,
                        'Sourates',
                        Icons.book,
                        Colors.purple,
                        'Liste des sourates',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SouratesListPage(),
                          ),
                        ),
                      ),
                      _buildDashboardCard(
                        context,
                        'Notifications',
                        Icons.notifications,
                        Colors.red,
                        'Voir notifications',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotificationsListPage(),
                          ),
                        ),
                      ),
                      _buildDashboardCard(
                        context,
                        'Frais Fontionnement',
                        Icons.payments,
                        Colors.teal,
                        'Voir les frais de fonctionnement',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FraisListPage(),
                          ),
                        ),
                      ),
                      _buildDashboardCard(
                        context,
                        'Progression',
                        Icons.trending_up,
                        Colors.blueGrey,
                        'Liste des progressions',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProgressionListPage(),
                          ),
                        ),
                      ),

                      _buildDashboardCard(
                        context,
                        'Message',
                        Icons.message,
                        Colors.greenAccent,
                        'Liste des messages',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MessagesListPage(),
                          ),
                        ),
                      ),
                      _buildDashboardCard(
                        context,
                        'Sadaqas',
                        Icons.monetization_on,
                        Colors.cyan,
                        'Liste des sadaqas',
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SadaqaListPage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStat(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 50,
      width: 1,
      color: Colors.grey[300],
    );
  }

  Widget _buildDashboardCard(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      String subtitle,
      VoidCallback onTap,
      ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.7),
                color,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}