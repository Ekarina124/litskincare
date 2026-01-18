// lib/screens/owner/chat_list_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/store_profile_provider.dart';
import 'chat_room_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProfileProvider>();
    final storeId = store.id;

    final stream = FirebaseFirestore.instance
        .collection('chats')
        .where('storeId', isEqualTo: storeId)
        .orderBy('updatedAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesan', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFFF4EDFF),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF4EDFF),
      body: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text("Belum ada percakapan", style: TextStyle(color: Colors.black54, fontFamily: 'Poppins')));
          }

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              final buyerName = d['buyerName'] ?? d['peerName'] ?? 'Pembeli';
              final lastMsg = d['lastMessage'] ?? '';
              final updatedAt = d['updatedAt'] is Timestamp ? (d['updatedAt'] as Timestamp).toDate() : null;
              final unreadForStore = (d['unreadForStore'] is int) ? d['unreadForStore'] as int : 0;

              return ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ChatRoomScreen(chatId: id, peerName: buyerName, storeId: storeId)),
                  );
                },
                leading: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.black54)),
                title: Text(buyerName, style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Poppins')),
                subtitle: Text(lastMsg, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Poppins')),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (updatedAt != null) Text(_formatTime(updatedAt), style: const TextStyle(fontSize: 12, color: Colors.black45)),
                    const SizedBox(height: 6),
                    if (unreadForStore > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFF6B32D0), borderRadius: BorderRadius.circular(12)),
                        child: Text(unreadForStore.toString(), style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'Poppins')),
                      )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  static String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays > 0) return "${diff.inDays}d";
    if (diff.inHours > 0) return "${diff.inHours}h";
    if (diff.inMinutes > 0) return "${diff.inMinutes}m";
    return "now";
  }
}