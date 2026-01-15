// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import '../services/api_service.dart';
//
// class GraphiquesScreen extends StatefulWidget {
//   final int eleveId;
//   final String eleveNom;
//
//   const GraphiquesScreen({
//     Key? key,
//     required this.eleveId,
//     required this.eleveNom,
//   }) : super(key: key);
//
//   @override
//   State<GraphiquesScreen> createState() => _GraphiquesScreenState();
// }
//
// class _GraphiquesScreenState extends State<GraphiquesScreen> {
//   List<dynamic> progressions = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     loadData();
//   }
//
//   Future<void> loadData() async {
//     try {
//       final data = await ApiService.getProgression(widget.eleveId);
//       setState(() {
//         progressions = data;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() => isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur: $e')),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Statistiques - ${widget.eleveNom}'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: isLoading
//           ? Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildProgressionGlobale(),
//             SizedBox(height: 24),
//             _buildBarChart(),
//             SizedBox(height: 24),
//             _buildPieChart(),
//             SizedBox(height: 24),
//             _buildLineChart(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildProgressionGlobale() {
//     if (progressions.isEmpty) return SizedBox();
//
//     final total = progressions.length;
//     final termines =
//         progressions.where((p) => p['statut'] == 'termine').length;
//     final enCours =
//         progressions.where((p) => p['statut'] == 'en_cours').length;
//     final moyenne = progressions
//         .map((p) => p['pourcentage_memorisation'] as int)
//         .reduce((a, b) => a + b) /
//         total;
//
//     return Card(
//       elevation: 4,
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Progression globale',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildStatItem('Moyenne', '${moyenne.toStringAsFixed(1)}%',
//                     Colors.blue),
//                 _buildStatItem('Terminées', '$termines', Colors.green),
//                 _buildStatItem('En cours', '$enCours', Colors.orange),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatItem(String label, String value, Color color) {
//     return Column(
//       children: [
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 28,
//             fontWeight: FontWeight.bold,
//             color: color,
//           ),
//         ),
//         SizedBox(height: 4),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.grey[600],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildBarChart() {
//     if (progressions.isEmpty) return SizedBox();
//
//     // Prendre les 10 dernières sourates
//     final data = progressions.take(10).toList();
//
//     return Card(
//       elevation: 4,
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Progression par sourate',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 16),
//             SizedBox(
//               height: 300,
//               child: BarChart(
//                 BarChartData(
//                   alignment: BarChartAlignment.spaceAround,
//                   maxY: 100,
//                   barTouchData: BarTouchData(enabled: true),
//                   titlesData: FlTitlesData(
//                     show: true,
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         getTitlesWidget: (value, meta) {
//                           if (value.toInt() >= data.length) return Text('');
//                           return Padding(
//                             padding: EdgeInsets.only(top: 8),
//                             child: Text(
//                               'S${data[value.toInt()]['sourate']['numero']}',
//                               style: TextStyle(fontSize: 12),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     leftTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         reservedSize: 40,
//                         getTitlesWidget: (value, meta) {
//                           return Text('${value.toInt()}%');
//                         },
//                       ),
//                     ),
//                     topTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                     rightTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                   ),
//                   gridData: FlGridData(show: true),
//                   borderData: FlBorderData(show: false),
//                   barGroups: List.generate(
//                     data.length,
//                         (index) => BarChartGroupData(
//                       x: index,
//                       barRods: [
//                         BarChartRodData(
//                           toY: data[index]['pourcentage_memorisation']
//                               .toDouble(),
//                           color: _getBarColor(
//                               data[index]['pourcentage_memorisation']),
//                           width: 20,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPieChart() {
//     if (progressions.isEmpty) return SizedBox();
//
//     final termines =
//         progressions.where((p) => p['statut'] == 'termine').length;
//     final enCours =
//         progressions.where((p) => p['statut'] == 'en_cours').length;
//     final revision =
//         progressions.where((p) => p['statut'] == 'revise').length;
//
//     return Card(
//       elevation: 4,
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Répartition par statut',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 16),
//             SizedBox(
//               height: 250,
//               child: PieChart(
//                 PieChartData(
//                   sections: [
//                     PieChartSectionData(
//                       value: termines.toDouble(),
//                       title: 'Terminé\n$termines',
//                       color: Colors.green,
//                       radius: 100,
//                       titleStyle: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     PieChartSectionData(
//                       value: enCours.toDouble(),
//                       title: 'En cours\n$enCours',
//                       color: Colors.orange,
//                       radius: 100,
//                       titleStyle: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     PieChartSectionData(
//                       value: revision.toDouble(),
//                       title: 'Révision\n$revision',
//                       color: Colors.blue,
//                       radius: 100,
//                       titleStyle: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ],
//                   sectionsSpace: 2,
//                   centerSpaceRadius: 0,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLineChart() {
//     if (progressions.isEmpty) return SizedBox();
//
//     // Trier par numéro de sourate
//     final sortedData = List<dynamic>.from(progressions)
//       ..sort((a, b) => a['sourate']['numero']
//           .compareTo(b['sourate']['numero']));
//
//     final spots = sortedData
//         .asMap()
//         .entries
//         .map((entry) => FlSpot(
//       entry.key.toDouble(),
//       entry.value['pourcentage_memorisation'].toDouble(),
//     ))
//         .toList();
//
//     return Card(
//       elevation: 4,
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Évolution de la progression',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 16),
//             SizedBox(
//               height: 250,
//               child: LineChart(
//                 LineChartData(
//                   gridData: FlGridData(show: true),
//                   titlesData: FlTitlesData(
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         interval: 5,
//                         getTitlesWidget: (value, meta) {
//                           if (value.toInt() >= sortedData.length)
//                             return Text('');
//                           return Text('S${value.toInt() + 1}');
//                         },
//                       ),
//                     ),
//                     leftTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         reservedSize: 40,
//                         getTitlesWidget: (value, meta) {
//                           return Text('${value.toInt()}%');
//                         },
//                       ),
//                     ),
//                     topTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                     rightTitles: AxisTitles(
//                       sideTitles: SideTitles(showTitles: false),
//                     ),
//                   ),
//                   borderData: FlBorderData(show: true),
//                   minX: 0,
//                   maxX: (sortedData.length - 1).toDouble(),
//                   minY: 0,
//                   maxY: 100,
//                   lineBarsData: [
//                     LineChartBarData(
//                       spots: spots,
//                       isCurved: true,
//                       color: Colors.green[700],
//                       barWidth: 3,
//                       dotData: FlDotData(show: true),
//                       belowBarData: BarAreaData(
//                         show: true,
//                         color: Colors.green.withOpacity(0.2),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Color _getBarColor(int pourcentage) {
//     if (pourcentage >= 80) return Colors.green;
//     if (pourcentage >= 50) return Colors.orange;
//     return Colors.red;
//   }
// }