// lib/screens/owner/chat_room_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatRoomScreen extends StatefulWidget {
  final String chatId;
  final String peerName;
  final String storeId;
  const ChatRoomScreen({super.key, required this.chatId, required this.peerName, required this.storeId});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // mark as read for store when open
    _markReadForStore();
  }

  Future<void> _markReadForStore() async {
    try {
      final chatRef = FirebaseFirestore.instance.collection('chats').doc(widget.chatId);
      await chatRef.update({'unreadForStore': 0});
    } catch (_) {}
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);

    final messagesRef = FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages');
    final chatRef = FirebaseFirestore.instance.collection('chats').doc(widget.chatId);

    try {
      // add message
      await messagesRef.add({
        'text': text,
        'fromId': widget.storeId,
        'fromName': 'Toko',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // update chat doc: lastMessage + updatedAt + increment unread counter for buyer
      await chatRef.update({
        'lastMessage': text,
        'updatedAt': FieldValue.serverTimestamp(),
        'unreadForBuyer': FieldValue.increment(1),
      });

      _ctrl.clear();
      await Future.delayed(const Duration(milliseconds: 100));
      _scroll.animateTo(_scroll.position.maxScrollExtent + 80, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengirim pesan')));
    } finally {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesRef = FirebaseFirestore.instance.collection('chats').doc(widget.chatId).collection('messages').orderBy('createdAt', descending: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.peerName, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFFF4EDFF),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      backgroundColor: const Color(0xFFF4EDFF),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: messagesRef.snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) return const Center(child: Text('Belum ada pesan', style: TextStyle(fontFamily: 'Poppins')));

                return ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final d = docs[i].data() as Map<String, dynamic>;
                    final fromId = d['fromId'] ?? '';
                    final text = d['text'] ?? '';
                    final isMine = fromId == widget.storeId;
                    return Align(
                      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMine ? const Color(0xFF6B32D0) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          text,
                          style: TextStyle(
                            color: isMine ? Colors.white : Colors.black87,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // input
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(hintText: 'Tulis pesan...', border: InputBorder.none),
                    style: const TextStyle(fontFamily: 'Poppins'),
                  ),
                ),
                IconButton(
                  onPressed: _sending ? null : _send,
                  icon: const Icon(Icons.send, color: Color(0xFF6B32D0)),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}