// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../services/api_service.dart';
//
// // ===================================================================
// // ÉCRAN DE CONVERSATION
// // ===================================================================
//
// class MessagerieScreen extends StatefulWidget {
//   final int userId;
//   final int autreUserId;
//   final String autreUserNom;
//
//   const MessagerieScreen({
//     Key? key,
//     required this.userId,
//     required this.autreUserId,
//     required this.autreUserNom,
//   }) : super(key: key);
//
//   @override
//   State<MessagerieScreen> createState() => _MessagerieScreenState();
// }
//
// class _MessagerieScreenState extends State<MessagerieScreen> {
//   List<dynamic> messages = [];
//   final TextEditingController _messageController = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   bool isLoading = true;
//   bool isSending = false;
//
//   @override
//   void initState() {
//     super.initState();
//     loadMessages();
//   }
//
//   @override
//   void dispose() {
//     _messageController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   Future<void> loadMessages() async {
//     setState(() => isLoading = true);
//
//     try {
//       final data = await ApiService.getConversation(widget.autreUserId);
//
//       if (mounted) {
//         setState(() {
//           messages = data;
//           isLoading = false;
//         });
//         _scrollToBottom();
//       }
//     } catch (e) {
//       print('❌ Erreur loadMessages: $e');
//       if (mounted) {
//         setState(() => isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Erreur: $e')),
//         );
//       }
//     }
//   }
//
//   Future<void> envoyerMessage() async {
//     if (_messageController.text.trim().isEmpty) return;
//
//     setState(() => isSending = true);
//
//     try {
//       await ApiService.envoyerMessage(
//         destinataireId: widget.autreUserId,
//         sujet: 'Conversation',
//         contenu: _messageController.text.trim(),
//       );
//
//       _messageController.clear();
//       await loadMessages();
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Erreur d\'envoi: $e')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => isSending = false);
//       }
//     }
//   }
//
//   void _scrollToBottom() {
//     if (_scrollController.hasClients) {
//       Future.delayed(const Duration(milliseconds: 100), () {
//         if (_scrollController.hasClients) {
//           _scrollController.animateTo(
//             _scrollController.position.maxScrollExtent,
//             duration: const Duration(milliseconds: 300),
//             curve: Curves.easeOut,
//           );
//         }
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(widget.autreUserNom),
//             const Text(
//               'Enseignant',
//               style: TextStyle(fontSize: 12),
//             ),
//           ],
//         ),
//         backgroundColor: Colors.green[700],
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: loadMessages,
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : messages.isEmpty
//                 ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.message,
//                     size: 80,
//                     color: Colors.grey[400],
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Aucun message',
//                     style: TextStyle(
//                       fontSize: 18,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Commencez la conversation !',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey[500],
//                     ),
//                   ),
//                 ],
//               ),
//             )
//                 : ListView.builder(
//               controller: _scrollController,
//               padding: const EdgeInsets.all(16),
//               itemCount: messages.length,
//               itemBuilder: (context, index) {
//                 final message = messages[index];
//                 if (message is Map) {
//                   return _buildMessageBubble(Map<String, dynamic>.from(message));
//                 }
//                 return const SizedBox();
//               },
//             ),
//           ),
//           _buildInputArea(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildMessageBubble(Map<String, dynamic> message) {
//
//     final expediteur = message['expediteur'];
//     final expediteurId = expediteur is Map ? expediteur['id'] : null;
//     final isMe = expediteurId == widget.userId;
//
//     final createdAt = message['created_at'];
//     final dateTime = createdAt != null ? DateTime.parse(createdAt) : DateTime.now();
//     final timeString = DateFormat('HH:mm').format(dateTime);
//
//     final contenu = message['contenu'] ?? '';
//     final lu = message['lu'] ?? false;
//
//     return Align(
//       alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//         constraints: BoxConstraints(
//           maxWidth: MediaQuery.of(context).size.width * 0.75,
//         ),
//         decoration: BoxDecoration(
//           color: isMe ? Colors.green[700] : Colors.grey[300],
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 5,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               contenu,
//               style: TextStyle(
//                 color: isMe ? Colors.white : Colors.black87,
//                 fontSize: 16,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   timeString,
//                   style: TextStyle(
//                     color: isMe ? Colors.white70 : Colors.black54,
//                     fontSize: 12,
//                   ),
//                 ),
//                 if (isMe) ...[
//                   const SizedBox(width: 4),
//                   Icon(
//                     lu ? Icons.done_all : Icons.done,
//                     size: 16,
//                     color: lu ? Colors.blue[300] : Colors.white70,
//                   ),
//                 ],
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInputArea() {
//     return Container(
//       padding: const EdgeInsets.all(8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.2),
//             blurRadius: 10,
//             offset: const Offset(0, -5),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Row(
//           children: [
//             Expanded(
//               child: TextField(
//                 controller: _messageController,
//                 decoration: InputDecoration(
//                   hintText: 'Écrivez votre message...',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(25),
//                     borderSide: BorderSide.none,
//                   ),
//                   filled: true,
//                   fillColor: Colors.grey[200],
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 10,
//                   ),
//                 ),
//                 maxLines: null,
//                 textInputAction: TextInputAction.newline,
//               ),
//             ),
//             const SizedBox(width: 8),
//             CircleAvatar(
//               backgroundColor: Colors.green[700],
//               radius: 24,
//               child: isSending
//                   ? const SizedBox(
//                 width: 20,
//                 height: 20,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                 ),
//               )
//                   : IconButton(
//                 icon: const Icon(Icons.send, color: Colors.white),
//                 onPressed: envoyerMessage,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ===================================================================
// // LISTE DES CONVERSATIONS
// // ===================================================================
//
// class ConversationsScreen extends StatefulWidget {
//   final int parentId;
//
//   const ConversationsScreen({Key? key, required this.parentId})
//       : super(key: key);
//
//   @override
//   State<ConversationsScreen> createState() => _ConversationsScreenState();
// }
//
// class _ConversationsScreenState extends State<ConversationsScreen> {
//   List<dynamic> conversations = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     loadConversations();
//   }
//
//   Future<void> loadConversations() async {
//     setState(() => isLoading = true);
//
//     try {
//       final data = await ApiService.getConversations();
//
//       if (mounted) {
//         setState(() {
//           conversations = data;
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('❌ Erreur loadConversations: $e');
//       if (mounted) {
//         setState(() {
//           // Données de test pour éviter l'écran vide
//           conversations = [
//             {
//               'autre_utilisateur': {
//                 'id': 1,
//                 'first_name': 'Enseignant',
//                 'last_name': 'Test'
//               },
//               'dernier_message': {
//                 'contenu': 'Pas de messages pour le moment',
//                 'created_at': DateTime.now().toIso8601String(),
//               },
//               'messages_non_lus': 0,
//             }
//           ];
//           isLoading = false;
//         });
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Impossible de charger les conversations'),
//           ),
//         );
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Messages'),
//         backgroundColor: Colors.green[700],
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: loadConversations,
//           ),
//         ],
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : conversations.isEmpty
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.inbox, size: 80, color: Colors.grey[400]),
//             const SizedBox(height: 16),
//             Text(
//               'Aucune conversation',
//               style: TextStyle(
//                 fontSize: 18,
//                 color: Colors.grey[600],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Commencez une nouvelle conversation',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey[500],
//               ),
//             ),
//           ],
//         ),
//       )
//           : RefreshIndicator(
//         onRefresh: loadConversations,
//         child: ListView.builder(
//           itemCount: conversations.length,
//           itemBuilder: (context, index) {
//             final conv = conversations[index];
//             if (conv is Map) {
//               return _buildConversationTile(Map<String, dynamic>.from(conv));
//             }
//             return const SizedBox();
//           },
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Fonctionnalité à venir : Nouveau message'),
//             ),
//           );
//         },
//         backgroundColor: Colors.green[700],
//         child: const Icon(Icons.edit),
//       ),
//     );
//   }
//
//   Widget _buildConversationTile(Map<String, dynamic> conv) {
//     final autreUser = conv['autre_utilisateur'];
//     if (autreUser is! Map) return const SizedBox();
//
//     final dernierMessage = conv['dernier_message'];
//     if (dernierMessage is! Map) return const SizedBox();
//
//     final nonLus = conv['messages_non_lus'] ?? 0;
//
//     final firstName = autreUser['first_name'] ?? 'Utilisateur';
//     final lastName = autreUser['last_name'] ?? '';
//     final autreUserId = autreUser['id'];
//     final contenu = dernierMessage['contenu'] ?? '';
//     final createdAt = dernierMessage['created_at'];
//
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       child: ListTile(
//         leading: CircleAvatar(
//           backgroundColor: Colors.green[700],
//           child: Text(
//             firstName[0].toUpperCase(),
//             style: const TextStyle(color: Colors.white),
//           ),
//         ),
//         title: Text(
//           '$firstName $lastName',
//           style: TextStyle(
//             fontWeight: nonLus > 0 ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//         subtitle: Text(
//           contenu,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: TextStyle(
//             color: nonLus > 0 ? Colors.black87 : Colors.grey[600],
//           ),
//         ),
//         trailing: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             Text(
//               _formatDate(createdAt ?? ''),
//               style: TextStyle(
//                 fontSize: 12,
//                 color: nonLus > 0 ? Colors.green[700] : Colors.grey[600],
//               ),
//             ),
//             if (nonLus > 0)
//               Container(
//                 margin: const EdgeInsets.only(top: 4),
//                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: Colors.green[700],
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(
//                   '$nonLus',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 12,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         onTap: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => MessagerieScreen(
//                 userId: widget.parentId,
//                 autreUserId: autreUserId,
//                 autreUserNom: '$firstName $lastName',
//               ),
//             ),
//           ).then((_) => loadConversations());
//         },
//       ),
//     );
//   }
//
//   String _formatDate(String dateString) {
//     if (dateString.isEmpty) return '';
//
//     try {
//       final date = DateTime.parse(dateString);
//       final now = DateTime.now();
//       final difference = now.difference(date);
//
//       if (difference.inDays == 0) {
//         return DateFormat('HH:mm').format(date);
//       } else if (difference.inDays == 1) {
//         return 'Hier';
//       } else if (difference.inDays < 7) {
//         return DateFormat('EEEE', 'fr_FR').format(date);
//       } else {
//         return DateFormat('dd/MM/yyyy').format(date);
//       }
//     } catch (e) {
//       return '';
//     }
//   }
// }