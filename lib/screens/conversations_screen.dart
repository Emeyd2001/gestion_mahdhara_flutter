import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ConversationsScreen extends StatelessWidget {
  final int userId;
  const ConversationsScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.getConversation(userId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: snapshot.data!.map((m) {
              return ListTile(
                title: Text(m['sujet']),
                subtitle: Text(m['contenu']),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
