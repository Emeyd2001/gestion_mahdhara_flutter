import 'package:flutter/material.dart';

class MessagesScreen extends StatelessWidget {
  final int parentId;
  const MessagesScreen({super.key, required this.parentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Messages")),
      body: const Center(
        child: Text("Ici s'afficheront les messages du parent"),
      ),
    );
  }
}
