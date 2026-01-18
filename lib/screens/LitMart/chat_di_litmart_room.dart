import 'package:flutter/material.dart';

class ChatDiLitmartRoom extends StatelessWidget {
  final String storeName;

  const ChatDiLitmartRoom({super.key, required this.storeName});

  static const _bg = Color(0xFFF2ECFF);

  @override
  Widget build(BuildContext context) {
    final messages = <_ChatMessage>[
      const _ChatMessage(text: 'Halo kak :))', isMe: false),
      const _ChatMessage(
          text: 'Halo kak, ada yang bisa dibantu?', isMe: true, time: '10:00pm'),
      const _ChatMessage(text: 'Mau tanya soal toner kak.', isMe: false),
      const _ChatMessage(text: 'Boleh kak, kulitnya tipe apa?', isMe: true),
      const _ChatMessage(text: 'Kayaknya kombinasi berminyak deh.', isMe: false),
    ];

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: const Color(0xFFE0E0E0),
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
            const CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage('assets/images/sample_profile.png'),
            ),
            const SizedBox(width: 8),
            Text(
              storeName,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Hari ini',
            style: TextStyle(fontSize: 11, color: Colors.black45),
          ),
          const SizedBox(height: 8),

          // ========= LIST CHAT =========
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];
                return Align(
                  alignment:
                  m.isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: m.isMe
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: m.isMe
                                ? const Color(0xFF2196F3)
                                : const Color(0xFF90CAF9),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(m.isMe ? 16 : 4),
                              bottomRight: Radius.circular(m.isMe ? 4 : 16),
                            ),
                          ),
                          child: Text(
                            m.text,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (m.time != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2, right: 4),
                            child: Text(
                              m.time!,
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.black45),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ========= INPUT BAR =========
          SafeArea(
            top: false,
            child: Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  // KAMERA (kiri)
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(width: 8),

                  // FIELD "Ketik Pesan" (tengah)
                  Expanded(
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD7CBFF), // ungu pastel
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'Ketik Pesan',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // TOMBOL SEND (kanan)
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.send,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isMe;
  final String? time;

  const _ChatMessage({
    required this.text,
    required this.isMe,
    this.time,
  });
}