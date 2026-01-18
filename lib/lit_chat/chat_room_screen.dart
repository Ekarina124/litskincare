import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({
    super.key,
    required this.roomId,
    required this.doctorId,
    required this.clientId,
    required this.doctorName,
  });

  final String roomId;
  final String doctorId;
  final String clientId;
  final String doctorName;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  final myUid = FirebaseAuth.instance.currentUser!.uid;
  bool get isDoctor => myUid == widget.doctorId;

  Timer? _timer;
  final ValueNotifier<int> _remaining = ValueNotifier(0);

  bool _sessionActive = false;
  bool _showOverlay = false;
  String _overlayMode = "waiting";

  StreamSubscription<DocumentSnapshot>? _roomSub;
  Map<String, dynamic>? _roomData;

  @override
  void initState() {
    super.initState();
    _listenRoom();

    // 🔑 DOKTER HADIR = SESI DIMULAI
    /*if (isDoctor) {
      FirebaseFirestore.instance
          .collection('chat_rooms')
          .doc(widget.roomId)
          .set({"status": "active"}, SetOptions(merge: true));
    }*/
  }

  @override
  void dispose() {
    _timer?.cancel();
    _roomSub?.cancel();
    _remaining.dispose();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // =====================================================
  // ROOM LISTENER
  // =====================================================
  void _listenRoom() {
    _roomSub = FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .snapshots()
        .listen((snap) {
          if (!snap.exists) return;
          _roomData = snap.data();
          _syncSession();
        });
  }

  void _syncSession() {
    if (_roomData == null) return;

    final status = _roomData!['status'] as String? ?? 'waiting';

    // ================= ENDED =================
    if (status == 'ended') {
      _timer?.cancel();
      setState(() {
        _sessionActive = false;
        _showOverlay = true;
        _overlayMode = "ended";
        _remaining.value = 0;
      });
      return;
    }

    // ================= WAITING =================
    if (status == 'waiting') {
      _timer?.cancel();

      setState(() {
        _sessionActive = false;
        _showOverlay = true;
        _overlayMode = "waiting";
      });

      return;
    }

    // ================= ACTIVE =================
    if (status == 'active') {
      final activatedAt = _roomData!['activatedAt'] as Timestamp?;
      if (activatedAt == null) return;

      final endTime = activatedAt.toDate().add(const Duration(minutes: 15));
      final now = DateTime.now();

      final remainingSeconds = endTime.difference(now).inSeconds;

      if (remainingSeconds <= 0) {
        FirebaseFirestore.instance
            .collection('chat_rooms')
            .doc(widget.roomId)
            .set({"status": "ended"}, SetOptions(merge: true));
        return;
      }

      if (!_sessionActive) {
        _remaining.value = remainingSeconds;

        setState(() {
          _sessionActive = true;
          _showOverlay = false;
        });

        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          _remaining.value -= 1;
        });

        /*if (_remaining.value <= 1) {
            t.cancel();
            FirebaseFirestore.instance
                .collection('chat_rooms')
                .doc(widget.roomId)
                .set({"status": "ended"}, SetOptions(merge: true));
          } else {
            _remaining.value -= 1;
          }*/
      }
    }
  }

  // =====================================================
  // MESSAGE
  // =====================================================
  Stream<QuerySnapshot> _messages() {
    return FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    final roomRef = FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId);

    // 🔥 TRIGGER AKTIF JIKA DOKTER KIRIM PESAN PERTAMA
    if (isDoctor) {
      final snap = await roomRef.get();
      final data = snap.data();

      // 🔒 AKTIVASI HANYA SEKALI SEUMUR HIDUP SESI
      if (data?['activatedAt'] == null) {
        await roomRef.set({
          "status": "active",
          "activatedAt": Timestamp.now(),
        }, SetOptions(merge: true));
      }
    }

    /*if (!_sessionActive && isDoctor) {
      await roomRef.set({
        "status": "active",
        "activatedAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }*/

    if (!_sessionActive && !isDoctor) return;

    /*final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    final roomRef = FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId);*/
    // 💬 SIMPAN PESAN
    await roomRef.collection('messages').add({
      "text": text,
      "senderId": myUid, // 🔥 FIX UTAMA
      "createdAt": FieldValue.serverTimestamp(),
    });

    await roomRef.set({
      "lastMessage": text,
      "lastAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    _msgCtrl.clear();
    _scroll();
  }

  void _scroll() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
      }
    });
  }

  String _fmt(int s) =>
      "${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}";

  Stream<DocumentSnapshot> _myProfile() {
    return FirebaseFirestore.instance
        .collection('users') // sesuaikan dengan koleksi user kamu
        .doc(myUid)
        .snapshots();
  }

  // =====================================================
  // UI
  // =====================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE6F4),
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            Container(
              height: 60,
              color: const Color(0xFFC9F0C1),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/home', // atau halaman utama user kamu
                        (route) => false,
                      );
                    },
                  ),
                  const CircleAvatar(radius: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: _myProfile(),
                      builder: (_, snap) {
                        if (!snap.hasData) {
                          return const Text("...");
                        }

                        final data = snap.data!.data() as Map<String, dynamic>;
                        final name = data['name'] ?? 'Tanpa Nama';

                        return Text(
                          isDoctor ? name : "Dr. ${widget.doctorName}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),

                  ValueListenableBuilder<int>(
                    valueListenable: _remaining,
                    builder: (_, v, __) => Text(
                      _fmt(v),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),

                  if (isDoctor)
                    IconButton(
                      icon: const Icon(
                        Icons.medical_information,
                        color: Colors.red,
                      ),
                      onPressed: () => _showPatientInfo(context),
                    ),
                ],
              ),
            ),

            // ================= CHAT =================
            Expanded(
              child: Stack(
                children: [
                  StreamBuilder<QuerySnapshot>(
                    stream: _messages(),
                    builder: (_, snap) {
                      if (!snap.hasData) return const SizedBox();
                      final docs = snap.data!.docs;

                      return ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
                        itemCount: docs.length,
                        itemBuilder: (_, i) {
                          final d = docs[i].data() as Map<String, dynamic>;
                          final me = d['senderId'] == myUid;

                          return Align(
                            alignment: me
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: me
                                    ? const Color(0xFF7B61FF) // dokter (ungu)
                                    : const Color(0xFF5DA9FF), // user (biru)
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(14),
                                  topRight: const Radius.circular(14),
                                  bottomLeft: Radius.circular(me ? 14 : 4),
                                  bottomRight: Radius.circular(me ? 4 : 14),
                                ),
                              ),
                              child: Text(
                                d['text'] ?? '',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),

                  if (_showOverlay)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black54,
                        child: Center(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _overlayMode == "waiting"
                                        ? "Sesi belum dimulai"
                                        : "Sesi berakhir",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (_overlayMode == "waiting")
                                    const SizedBox(height: 8),
                                  if (_overlayMode == "waiting")
                                    ValueListenableBuilder<int>(
                                      valueListenable: _remaining,
                                      builder: (_, v, __) =>
                                          Text("Menunggu sesi dimulai"),
                                      //Text("Mulai dalam ${_fmt(v)}"),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ================= INPUT =================
            // ================= INPUT =================
            if (_sessionActive || isDoctor)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                color: Colors.white,
                child: isDoctor
                    ? _doctorInputBar() // 👨‍⚕️ dokter
                    : _userInputBar(), // 👤 user
              )
            else
              Container(
                padding: const EdgeInsets.all(14),
                color: Colors.white,
                child: const Text(
                  "Tidak bisa mengirim pesan",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // INFO PASIEN (DOKTER)
  // =====================================================
  void _showPatientInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('chat_rooms')
              .doc(widget.roomId)
              .snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final data = snap.data!.data() as Map<String, dynamic>?;

            if (data == null || data['clientInfo'] == null) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Text("Data tambahan pasien belum diisi"),
              );
            }

            final info = data['clientInfo'] as Map<String, dynamic>;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Data Tambahan Pasien",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  _infoRow("Nama Lengkap", info['namaLengkap']),
                  _infoRow("Tanggal Lahir", info['tanggalLahir']),
                  _infoRow("Usia", info['usia']),
                  _infoRow("Riwayat Alergi", info['riwayatAlergi']),
                  _infoRow("Jenis Kulit", info['jenisKulit']),
                  _infoRow("Skincare Rutin", info['skincareRutin']),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _infoRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value?.toString() ?? "-")),
        ],
      ),
    );
  }

  void showEndSessionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Akhiri Sesi"),
        content: const Text("Apakah Anda ingin mengakhiri sesi ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tidak"),
          ),
          ElevatedButton(
            onPressed: () {
              FirebaseFirestore.instance
                  .collection('chat_rooms')
                  .doc(widget.roomId)
                  .set({"status": "ended"}, SetOptions(merge: true));
              Navigator.pop(context);
            },
            child: const Text("Ya"),
          ),
        ],
      ),
    );
  }

  //buat tampilan user
  Widget _userInputBar() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          children: [
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.star, size: 14),
              label: const Text("Beri Bintang", style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                backgroundColor: const Color(0xFFEDE7FF),
                foregroundColor: Colors.deepPurple,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(height: 6),
            IconButton(icon: const Icon(Icons.camera_alt), onPressed: () {}),
          ],
        ),

        const SizedBox(width: 8),

        Expanded(
          child: TextField(
            controller: _msgCtrl,
            decoration: InputDecoration(
              hintText: "Ketik Pesan",
              filled: true,
              fillColor: const Color(0xFFDAD2FF),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        const SizedBox(width: 6),

        IconButton(icon: const Icon(Icons.send), onPressed: _send),
      ],
    );
  }

  //input user versi
  Widget _doctorInputBar() {
    return Row(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.centerRight,
            children: [
              TextField(
                controller: _msgCtrl,
                decoration: InputDecoration(
                  hintText: "Tulis respon dokter...",
                  filled: true,
                  fillColor: const Color(0xFFDAD2FF),
                  contentPadding: const EdgeInsets.fromLTRB(16, 12, 100, 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              Positioned(
                right: 8,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.attach_file, size: 20),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.camera_alt, size: 20),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 6),

        IconButton(icon: const Icon(Icons.send), onPressed: _send),

        IconButton(
          icon: const Icon(
            Icons.assignment_turned_in_outlined,
            color: Colors.black,
          ),
          onPressed: showEndSessionDialog,
        ),
      ],
    );
  }
}
//revisi 2