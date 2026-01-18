import 'package:flutter/material.dart';
import 'chat_di_litmart_room.dart';

class ChatDiLitmartList extends StatelessWidget {
  const ChatDiLitmartList({super.key});

  static const _bg = Color(0xFFF2ECFF);
  static const _card = Color(0xFFE4D5FF);
  static const _text = Color(0xFF1F1F1F);

  @override
  Widget build(BuildContext context) {
    final chats = <_ChatPreview>[
      const _ChatPreview(name: 'Toko Lify', dateLabel: 'Hari ini'),
      const _ChatPreview(name: 'Toko Yeye', dateLabel: 'Hari ini'),
      const _ChatPreview(name: 'Toko Ke Iontong', dateLabel: '04/11/2025'),
      const _ChatPreview(name: 'Toko Aja', dateLabel: '03/11/2025'),
      const _ChatPreview(name: 'Toko Aa', dateLabel: '02/11/2025'),
      const _ChatPreview(name: 'Toko Apaja', dateLabel: '01/11/2025'),
    ];

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _text),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Chat',
          style: TextStyle(
            color: _text,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),

      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        itemCount: chats.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final c = chats[i];
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatDiLitmartRoom(storeName: c.name),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage('assets/images/sample_profile.png'),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      c.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _text,
                      ),
                    ),
                  ),

                  Text(
                    c.dateLabel,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChatPreview {
  final String name;
  final String dateLabel;

  const _ChatPreview({
    required this.name,
    required this.dateLabel,
  });
}