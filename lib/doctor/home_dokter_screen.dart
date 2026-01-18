import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../lit_chat/chat_room_screen.dart';

class HomeDokterScreen extends StatefulWidget {
  const HomeDokterScreen({super.key});

  @override
  State<HomeDokterScreen> createState() => _HomeDokterScreenState();
}

class _HomeDokterScreenState extends State<HomeDokterScreen> {
  bool isOnline = false;
  bool isTabJadwal = true;
  int bottomIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadOnlineStatus();
  }

  // ===================== LOAD STATUS ONLINE =====================
  Future<void> _loadOnlineStatus() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (!mounted) return;

    if (snap.exists) {
      setState(() {
        isOnline = snap.data()?['isOnline'] == true;
      });
    }
  }

  // ===================== UPDATE ONLINE STATUS =====================
  Future<void> _updateOnlineStatus(bool value) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => isOnline = value);

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      "isOnline": value,
    });
  }

  // ===================== LOGOUT =====================
  Future<void> _logoutUser() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  // ===================== BUILD =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2ECF8),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 12),
            _buildTabs(),
            const SizedBox(height: 10),
            Expanded(child: _buildJadwalFromChatRooms()),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(top: false, child: _buildBottomNav()),
    );
  }

  // ===================== HEADER =====================
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: Row(
        children: [
          Switch(
            value: isOnline,
            activeColor: Colors.green,
            onChanged: _updateOnlineStatus,
          ),
          const Spacer(),
          const Icon(Icons.medical_services, size: 36),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text("Logout"),
                  content: const Text("Yakin ingin logout?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text("Batal"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text("Logout"),
                    ),
                  ],
                ),
              );
              if (ok == true) _logoutUser();
            },
          ),
        ],
      ),
    );
  }

  // ===================== TABS =====================
  Widget _buildTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _tabButton('Jadwal', isTabJadwal, () {
          setState(() => isTabJadwal = true);
        }),
        const SizedBox(width: 10),
        _tabButton('Riwayat', !isTabJadwal, () {
          setState(() => isTabJadwal = false);
        }),
      ],
    );
  }

  Widget _tabButton(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFA3D39F) : const Color(0xFFE8E8E8),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.black54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ===================== STREAM chat_rooms =====================
  Widget _buildJadwalFromChatRooms() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Center(child: Text('User belum login'));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chat_rooms')
          // 🔥 FIX UTAMA (hilangkan warning + bug)
          .where('doctorId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snap.data!.docs;

        final filtered = docs.where((d) {
          final data = d.data() as Map<String, dynamic>;
          final status = data['status'] ?? 'waiting';
          return isTabJadwal ? status != 'ended' : status == 'ended';
        }).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Text(
              isTabJadwal
                  ? "Belum ada pasien hari ini"
                  : "Belum ada riwayat konsultasi",
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filtered.length,
          itemBuilder: (_, i) {
            final doc = filtered[i];
            final data = doc.data() as Map<String, dynamic>;

            final roomId = doc.id;
            final name =
                data['clientName'] ??
                data['clientInfo']?['namaLengkap'] ??
                'Pasien';
            final time = _formatTime(data['startAt']);
            final status = data['status'] ?? 'waiting';

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatRoomScreen(
                      roomId: roomId,
                      doctorId: data['doctorId'],
                      clientId: data['clientId'],
                      doctorName: data['doctorName'] ?? '',
                    ),
                  ),
                );
              },
              child: _jadwalItem(name, time, status),
            );
          },
        );
      },
    );
  }

  // ===================== FORMAT =====================
  String _formatTime(dynamic value) {
    if (value is! Timestamp) return '-';
    final dt = value.toDate();
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  // ===================== ITEM =====================
  Widget _jadwalItem(String name, String time, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE4D6F4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: status == 'active'
                      ? Colors.green
                      : status == 'ended'
                      ? Colors.red
                      : Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: const TextStyle(fontSize: 10, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===================== BOTTOM NAV =====================
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: bottomIndex,
      onTap: (i) {
        if (i == bottomIndex) return;
        setState(() => bottomIndex = i);

        if (i == 0) {
          Navigator.pushReplacementNamed(context, '/homeDokter');
        } else if (i == 1) {
          Navigator.pushReplacementNamed(context, '/chatListDokter');
        } else if (i == 2) {
          Navigator.pushReplacementNamed(context, '/profileDokter');
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today_outlined),
          label: 'Jadwal',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          label: 'Chat',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    );
  }
}
