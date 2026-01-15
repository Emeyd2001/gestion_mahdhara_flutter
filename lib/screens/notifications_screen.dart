import 'package:flutter/material.dart';
import '../services/api_service.dart';

class NotificationsScreen extends StatelessWidget {
  final int? parentId;
  const NotificationsScreen({super.key, this.parentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      // body: FutureBuilder<List<dynamic>>(
      //   future: ApiService.getNotifications(),
      //   builder: (context, snapshot) {
      //     if (!snapshot.hasData) {
      //       return const Center(child: CircularProgressIndicator());
      //     }
      //     return ListView(
      //       children: snapshot.data!.map((n) {
      //         return ListTile(
      //           title: Text(n['titre']),
      //           subtitle: Text(n['message']),
      //         );
      //       }).toList(),
      //     );
      //   },
      // ),
    );
  }
}
