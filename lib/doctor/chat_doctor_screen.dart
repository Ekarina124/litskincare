// chat_doctor_screen_final_demo_30s.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatDoctorScreen extends StatefulWidget {
  const ChatDoctorScreen({
    super.key,
    required this.roomId,
    required this.clientId,
    required this.clientName,
    this.clientPhoto = '',
    this.forceOpen = false,
  });

  final String roomId;
  final String clientId;
  final String clientName;
  final String clientPhoto;
  final bool forceOpen;

  @override
  State<ChatDoctorScreen> createState() => _ChatDoctorScreenState();
}

class _ChatDoctorScreenState extends State<ChatDoctorScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  Timer? _timer;
  final ValueNotifier<int> _remaining = ValueNotifier(0);

  bool _sessionActive = false;
  bool _showOverlay = false;
  Map<String, dynamic>? _roomData;
  bool _isEnding = false;

  StreamSubscription<DocumentSnapshot>? _roomSub;

  @override
  void initState() {
    super.initState();
    _listenRoom();
    _initTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _remaining.dispose();
    _ctrl.dispose();
    _scrollCtrl.dispose();
    _roomSub?.cancel();
    super.dispose();
  }

  // -----------------------
  // Realtime listener
  // -----------------------
  void _listenRoom() {
    _roomSub = FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .snapshots()
        .listen((snap) {
      if (!snap.exists) return;

      _roomData = snap.data();
      _syncSessionState();
    });
  }

  // -----------------------
  // Session logic FIX — DEMO 30s SLOT
  // -----------------------
  void _syncSessionState() {
    if (_roomData == null) return;

    final status = (_roomData!['status'] as String?) ?? 'waiting';
    final canBefore = _roomData!['canChatBeforeSchedule'] as bool? ?? false;
    final startTs = _roomData!['startAt'] as Timestamp?;

    // —————————————
    // If already ended
    // —————————————
    if (status == 'ended') {
      _sessionActive = false;
      _showOverlay = true;
      _stopTimer();
      _remaining.value = 0;
      setState(() {});
      return;
    }

    // —————————————
    // Waiting (not started yet)
    // —————————————
    if (status == 'waiting' && startTs == null && !widget.forceOpen && !canBefore) {
      _sessionActive = false;
      _showOverlay = false;
      _stopTimer();
      _remaining.value = 0;
      setState(() {});
      return;
    }

    // —————————————
    // Force-open or allowed before schedule
    // —————————————
    if (widget.forceOpen || canBefore) {
      _sessionActive = true;
      _showOverlay = false;
      if (_remaining.value <= 0) _remaining.value = 30; // DEMO TIMER
      _startCountdownIfNeeded();
      setState(() {});
      return;
    }

    // —————————————
    // There is startAt from server
    // —————————————
    if (startTs != null) {
      final start = startTs.toDate();
      final now = DateTime.now();

      final elapsed = now.difference(start).inSeconds;
      final remain = 30 - elapsed; // DEMO MODE 30 seconds only

      _remaining.value = remain > 0 ? remain : 0;
      _sessionActive = remain > 0 && status == 'active';
      _showOverlay = !_sessionActive;

      if (_sessionActive) {
        _startCountdownIfNeeded();
      } else {
        _stopTimer();
      }

      setState(() {});
      return;
    }

    // —————————————
    // If server says active but no startAt yet
    // —————————————
    if (status == 'active') {
      _sessionActive = true;
      _showOverlay = false;

      if (_remaining.value <= 0) _remaining.value = 30; // DEMO TIMER

      _startCountdownIfNeeded();
      setState(() {});
      return;
    }

    // default
    _sessionActive = false;
    _showOverlay = false;
    _stopTimer();
    _remaining.value = 0;
    setState(() {});
  }

  void _startCountdownIfNeeded() {
    if (_remaining.value <= 0) {
      _remaining.value = 30; // DEMO TIMER
    }

    if (_timer != null && _timer!.isActive) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (_remaining.value <= 1) {
        t.cancel();
        _remaining.value = 0;

        if (mounted) {
          _sessionActive = false;
          _showOverlay = true;
          setState(() {});
        }

        // update firestore to ended
        try {
          await FirebaseFirestore.instance
              .collection('chat_rooms')
              .doc(widget.roomId)
              .set({"status": "ended", "endedAt": FieldValue.serverTimestamp()},
                  SetOptions(merge: true));
        } catch (_) {}

      } else {
        _remaining.value -= 1;
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  // -----------------------
  // Init timer
  // -----------------------
  Future<void> _initTimer() async {
    final ref = FirebaseFirestore.instance.collection('chat_rooms').doc(widget.roomId);

    final snap = await ref.get();
    if (!snap.exists) return;

    _roomData = snap.data();

    final canBefore = _roomData?['canChatBeforeSchedule'] as bool? ?? false;

    if (widget.forceOpen || canBefore) {
      _sessionActive = true;
      _showOverlay = false;

      if (_remaining.value <= 0) _remaining.value = 30; // DEMO TIMER
    }

    _syncSessionState();
  }

  // -----------------------
  // Messages
  // -----------------------
  Stream<QuerySnapshot> _messagesStream() {
    return FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(widget.roomId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots();
  }

  Future<void> _sendMessage() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    if (!_sessionActive && !widget.forceOpen) return;

    final roomRef = FirebaseFirestore.instance.collection('chat_rooms').doc(widget.roomId);
    final msgRef = roomRef.collection('messages').doc();

    final batch = FirebaseFirestore.instance.batch();
    batch.set(msgRef, {
      "messageId": msgRef.id,
      "text": text,
      "senderId": FirebaseAuth.instance.currentUser!.uid,
      "createdAt": FieldValue.serverTimestamp()
    });

    batch.set(roomRef, {
      "lastMessage": text,
      "lastAt": FieldValue.serverTimestamp()
    }, SetOptions(merge: true));

    await batch.commit();
    _ctrl.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // -----------------------
  // End session button
  // -----------------------
  Future<void> _confirmEndSession() async {
    if (_isEnding) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Apakah Anda ingin mengakhiri sesi ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Tidak")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Ya")),
        ],
      ),
    );

    if (ok != true) return;

    setState(() => _isEnding = true);

    try {
      final roomRef = FirebaseFirestore.instance.collection('chat_rooms').doc(widget.roomId);
      final bookingRef = FirebaseFirestore.instance.collection('booking_chat').doc(widget.roomId);

      final batch = FirebaseFirestore.instance.batch();
      batch.set(roomRef, {
        "status": "ended",
        "endedAt": FieldValue.serverTimestamp()
      }, SetOptions(merge: true));

      batch.set(bookingRef, {
        "status": "completed",
        "updatedAt": FieldValue.serverTimestamp()
      }, SetOptions(merge: true));

      await batch.commit();

      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {} finally {
      if (mounted) setState(() => _isEnding = false);
    }
  }

  // -----------------------
  // Small UI helpers
  // -----------------------
  String _timeFormat(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(value),
          )
        ],
      ),
    );
  }

  Future<void> _showClientInfo() async {
    Map<String, dynamic>? info = _roomData?['clientInfo'];

    if (info == null) {
      final snap = await FirebaseFirestore.instance.collection('users').doc(widget.clientId).get();
      info = snap.data()?['clientInfo'] ?? {};
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.45,
        builder: (_, controller) => Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: ListView(
            controller: controller,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 26, backgroundImage: widget.clientPhoto.isNotEmpty ? NetworkImage(widget.clientPhoto) : null),
                  const SizedBox(width: 12),
                  Expanded(child: Text(info?['namaLengkap'] ?? widget.clientName, style: const TextStyle(fontWeight: FontWeight.bold))),
                  Text(info?['usia']?.toString() ?? "-"),
                ],
              ),
              const SizedBox(height: 16),
              _infoRow("Tanggal lahir", info?['tanggalLahir'] ?? "-"),
              _infoRow("Riwayat alergi", info?['riwayatAlergi'] ?? "-"),
              _infoRow("Jenis kulit", info?['jenisKulit'] ?? "-"),
              _infoRow("Skincare rutin", info?['skincareRutin'] ?? "-"),
            ],
          ),
        ),
      ),
    );
  }

  // -----------------------
  // Build UI
  // -----------------------
  @override
  Widget build(BuildContext context) {
    final headerColor = const Color(0xFFA8E6A1);

    return Scaffold(
      backgroundColor: const Color(0xFFEDE6F4),

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          color: headerColor,
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
                CircleAvatar(radius: 20, backgroundImage: widget.clientPhoto.isNotEmpty ? NetworkImage(widget.clientPhoto) : null),
                const SizedBox(width: 10),
                Expanded(child: Text(widget.clientName, style: const TextStyle(fontWeight: FontWeight.bold))),
                ValueListenableBuilder<int>(
                  valueListenable: _remaining,
                  builder: (_, v, __) => Text(
                    _timeFormat(v),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: (!_sessionActive || v <= 10) ? Colors.red : Colors.black,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.perm_contact_cal_outlined),
                  onPressed: _showClientInfo,
                ),
              ],
            ),
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 6),
            const Text("Hari ini", style: TextStyle(color: Colors.black54)),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _messagesStream(),
                builder: (_, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());

                  final docs = snap.data!.docs;

                  return ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 120),
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final d = docs[i].data() as Map<String, dynamic>;
                      final me = d['senderId'] == FirebaseAuth.instance.currentUser!.uid;

                      return Align(
                        alignment: me ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.all(6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: me ? const Color(0xFF4A8CFF) : const Color(0xFFD6C7FF),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(10),
                              topRight: const Radius.circular(10),
                              bottomLeft: Radius.circular(me ? 10 : 2),
                              bottomRight: Radius.circular(me ? 2 : 10),
                            ),
                          ),
                          child: Text(d['text'] ?? "", style: const TextStyle(color: Colors.white)),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            if (_showOverlay)
              Container(
                color: Colors.black54,
                height: 120,
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text("Sesi berakhir", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text("Anda tidak dapat mengirim pesan", style: TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            _buildInputArea(),
          ],
        ),
      ),

      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: FloatingActionButton(
          onPressed: _confirmEndSession,
          backgroundColor: Colors.deepPurple,
          child: const Icon(Icons.check, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.camera_alt, color: Colors.black54),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.black54),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.photo_library, color: Colors.black54),
            onPressed: () {},
          ),

          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFD9CFF7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: _ctrl,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Ketik pesan...",
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          Container(
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
