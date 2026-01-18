import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dokter_card.dart';
import 'chat_room_screen.dart';

class LitChatScreen extends StatefulWidget {
  const LitChatScreen({super.key});

  @override
  State<LitChatScreen> createState() => _LitChatScreenState();
}

class _LitChatScreenState extends State<LitChatScreen> {
  bool isSpesialisSelected = true;
  final uid = FirebaseAuth.instance.currentUser?.uid;

  Future<DocumentSnapshot?> _findActiveRoom(String doctorId) async {
    if (uid == null) return null;

    final snap = await FirebaseFirestore.instance
        .collection('chat_rooms')
        .where('clientId', isEqualTo: uid)
        .where('doctorId', isEqualTo: doctorId)
        .where('status', whereIn: ['waiting', 'active', 'waiting_time'])
        .limit(1)
        .get();

    if (snap.docs.isNotEmpty) {
      return snap.docs.first;
    }
    return null;
  }

  // =======================
  // STREAM DOKTER
  // =======================
  Stream<QuerySnapshot> getDoctors() {
    return FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'dokter')
        .snapshots();
  }

  // =======================
  // STREAM RIWAYAT CHAT
  // =======================
  Stream<QuerySnapshot> getMyChatRooms() {
    if (uid == null) return const Stream.empty();
    return FirebaseFirestore.instance
        .collection('chat_rooms')
        .where('clientId', isEqualTo: uid)
        .orderBy('lastAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    //final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: const Color(0xFFF2EFF8),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _buildTabs(),
          const SizedBox(height: 12),
          Expanded(
            child: isSpesialisSelected ? _buildDoctorList() : _buildRiwayat(),
          ),
        ],
      ),
    );
  }

  // =======================
  // APP BAR
  // =======================
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFC9A8F4),
      elevation: 0,
      centerTitle: true,
      title: const Text(
        "Lit-Chat",
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
    );
  }

  // =======================
  // TABS
  // =======================
  Widget _buildTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _tabButton(
          "Spesialis",
          isSpesialisSelected,
          () => setState(() => isSpesialisSelected = true),
        ),
        const SizedBox(width: 10),
        _tabButton(
          "Riwayat",
          !isSpesialisSelected,
          () => setState(() => isSpesialisSelected = false),
        ),
      ],
    );
  }

  Widget _tabButton(String text, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFC9A8F4) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.purple.shade200),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.black : Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LIST DOKTER (LIT-CHAT)
  // ============================================================
  Widget _buildDoctorList() {
    return StreamBuilder<QuerySnapshot>(
      stream: getDoctors(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text("Belum ada dokter terdaftar"));
        }

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(
            14,
            6,
            14,
            100 + MediaQuery.of(context).padding.bottom,
          ),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final doctorId = docs[i].id;

            final double rating = (data['ratingAvg'] ?? 0).toDouble();
            final int harga = data['tarif'] ?? 0;
            final bool isOnline = data['isOnline'] ?? false;

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFFD6B4F3),
                    backgroundImage:
                        (data['fotoProfil'] != null &&
                            data['fotoProfil'].toString().isNotEmpty)
                        ? NetworkImage(data['fotoProfil'])
                        : null,
                    child: data['fotoProfil'] == null
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  const SizedBox(width: 12),

                  // INFO
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['nama'] ?? '-',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          data['spesialis'] ?? '-',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),

                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 18,
                            ),
                            Text(
                              " ${rating.toStringAsFixed(1)}/5",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: isOnline ? Colors.green : Colors.redAccent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isOnline ? "Online" : "Offline",
                              style: TextStyle(
                                color: isOnline
                                    ? Colors.green
                                    : Colors.redAccent,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // HARGA + CHAT
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "Rp $harga",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () async {
                          final roomDoc = await _findActiveRoom(doctorId);

                          if (roomDoc != null) {
                            final data = roomDoc.data() as Map<String, dynamic>;

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatRoomScreen(
                                  roomId: roomDoc.id,
                                  doctorId: data['doctorId'],
                                  clientId: data['clientId'],
                                  doctorName: data['doctorName'] ?? data['nama'] ?? '',
                                ),
                              ),
                            );
                            return;
                          }

                          // ❌ BELUM ADA ROOM → FLOW BARU
                          _openDoctorModal(
                            doctorId: doctorId,
                            imagePath: data['fotoProfil'] ?? '',
                            nama: data['nama'] ?? '',
                            spesialis: data['spesialis'] ?? '',
                            harga: harga,
                            alumnus: data['dokterData']?['alumnus'] ?? '-',
                            praktikDi: data['praktikDi'] ?? '-',
                            noSTR: data['noSTR'] ?? '-',
                            noSIP: data['sip'] ?? '-',
                          );
                        },

                        /*onPressed: () {
                          _openDoctorModal(
                            doctorId: doctorId,
                            imagePath: data['fotoProfil'] ?? '',
                            nama: data['nama'] ?? '',
                            spesialis: data['spesialis'] ?? '',
                            harga: harga,
                            alumnus:
                                data['dokterData']?['alumnus'] ?? '-',
                            praktikDi: data['praktikDi'] ?? '-',
                            noSTR: data['noSTR'] ?? '-',
                            noSIP: data['sip'] ?? '-',
                          );
                        },*/
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD6B4F3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          "Chat",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // RIWAYAT CHAT
  // ============================================================
  Widget _buildRiwayat() {
    return StreamBuilder<QuerySnapshot>(
      stream: getMyChatRooms(),
      builder: (_, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snap.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text("Belum ada riwayat konsultasi"));
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(
            14,
            6,
            14,
            100 + MediaQuery.of(context).padding.bottom,
          ),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final d = docs[i].data() as Map<String, dynamic>;
            final roomId = docs[i].id;

            final doctorName = d['doctorName'] ?? 'Dokter';
            final lastMessage = d['lastMessage'] ?? '-';
            final Timestamp? lastAt = d['lastAt'];

            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatRoomScreen(
                      doctorId: d['doctorId'] ?? '',
                      clientId: uid ?? '',
                      doctorName: doctorName,
                      roomId: roomId,
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFFD6B4F3),
                      child: Text(
                        doctorName[0].toUpperCase(),
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctorName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            lastMessage,
                            style: const TextStyle(color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    if (lastAt != null)
                      Text(
                        _formatLastAt(lastAt.toDate()),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatLastAt(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inDays >= 1) return "${d.day}/${d.month}";
    if (diff.inHours >= 1) return "${diff.inHours}h";
    if (diff.inMinutes >= 1) return "${diff.inMinutes}m";
    return "now";
  }

  // ============================================================
  // OPEN DOKTER MODAL
  // ============================================================
  void _openDoctorModal({
    required String doctorId,
    required String imagePath,
    required String nama,
    required String spesialis,
    required int harga,
    required String alumnus,
    required String praktikDi,
    required String noSTR,
    required String noSIP,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black26,
      builder: (_) => DokterModalCard(
        parentContext: context,
        doctorId: doctorId,
        imagePath: imagePath,
        nama: nama,
        spesialis: spesialis,
        harga: harga,
        alumnus: alumnus,
        praktikDi: praktikDi,
        noSTR: noSTR,
        noSIP: noSIP,
      ),
    );
  }
}

// =======================================================
// BOTTOM NAV
// =======================================================
/*enum BottomTab { learn, chat, mart }

class BottomNav extends StatelessWidget {
  final BottomTab active;
  const BottomNav({required this.active, super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 80,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _navButton(context, Icons.info_outline, BottomTab.learn, "/learn"),
            _navButton(context, Icons.chat_bubble_outline, BottomTab.chat, "/litchat"),
            _navButton(context, Icons.shopping_bag_outlined, BottomTab.mart, "/mart"),
          ],
        ),
      ),
    );
  }

  Widget _navButton(
      BuildContext context, IconData icon, BottomTab tab, String route) {
    final isActive = tab == active;
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: () {
        if (!isActive) {
          Navigator.pushReplacementNamed(context, route);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? const Color(0xFFC9A8F4) : Colors.transparent,
        ),
        child: Icon(icon, size: 26, color: Colors.black),
      ),
    );
  }
}*/
//ini revisi
