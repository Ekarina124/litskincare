import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chat_room_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RulesBeforeChat extends StatefulWidget {
  final String doctorId;
  final String doctorName;
  final String roomId;

  const RulesBeforeChat({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.roomId,
  });

  @override
  State<RulesBeforeChat> createState() => _RulesBeforeChatState();
}

class _RulesBeforeChatState extends State<RulesBeforeChat> {
  bool agreed = false;
  bool _checking = false;

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF2ECFF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text(
          "Aturan Konsultasi",
          style: TextStyle(color: Colors.black),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
          child: Column(
            children: [
              Expanded(child: _rulesCard()),
              const SizedBox(height: 10),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: agreed,
                    onChanged: (v) => setState(() => agreed = v ?? false),
                  ),
                  const Expanded(
                    child: Text(
                      "Saya menyetujui seluruh aturan konsultasi dan siap melanjutkan.",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: (agreed && !_checking) ? _confirm : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _checking
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : const Text(
                          "Setuju & Masuk Chat",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =======================================================
  // UI RULES CARD (TIDAK DIUBAH)
  // =======================================================
  Widget _rulesCard() {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "⚠ Aturan Konsultasi Lit-Chat",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Text("1. Ketentuan Waktu", style: _title()),
            const SizedBox(height: 10),
            _bullet("Durasi sesi adalah 15 menit sejak dokter merespons pertama."),
            _bullet("Hitungan waktu tidak akan berhenti walaupun Anda slow respon."),
            _bullet("Konsultasi selesai otomatis jika waktu habis."),

            const SizedBox(height: 20),

            Text("2. Ketentuan Selama Chat", style: _title()),
            const SizedBox(height: 10),
            _bullet("Gunakan bahasa sopan dan jelas."),
            _bullet("Tidak diperbolehkan mengirim konten berbahaya."),
            _bullet("Foto wajah atau area kulit boleh dikirim jika diperlukan."),

            const SizedBox(height: 20),

            Text("3. Refund & Pembatalan", style: _title()),
            const SizedBox(height: 10),
            _bullet("Refund hanya berlaku maksimal 1 jam sebelum sesi dimulai."),
            _bullet("Tidak ada refund jika timer sudah berjalan."),

            const SizedBox(height: 20),

            Text("4. Privasi & Kerahasiaan", style: _title()),
            const SizedBox(height: 10),
            _bullet("Data dan percakapan Anda dijaga kerahasiaannya."),
            _bullet("Dokter hanya melihat data yang Anda kirim."),

            const SizedBox(height: 28),

            const Text(
              "Centang persetujuan di bawah untuk melanjutkan.",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _title() => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
      );

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("•  ", style: TextStyle(fontSize: 14)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // =======================================================
  // LOGIKA FINAL SESUAI DISKUSI KITA
  // =======================================================
  Future<void> _confirm() async {
    setState(() => _checking = true);

    try {
      final roomRef = FirebaseFirestore.instance
          .collection('chat_rooms')
          .doc(widget.roomId);

      final snap = await roomRef.get();
      if (!snap.exists) return;

      final data = snap.data()!;
      final startAt = data['startAt'] as Timestamp?;
      final endAt = data['endAt'] as Timestamp?;

      final now = DateTime.now();

      // ❗ RULES TIDAK BOLEH AKTIFKAN CHAT
      // ❗ RULES HANYA GERBANG MASUK
      // CHAT AKTIF HANYA JIKA WAKTU VALID

      final bool isChatTimeValid =
          startAt != null &&
          endAt != null &&
          now.isAfter(startAt.toDate()) &&
          now.isBefore(endAt.toDate());

      if (!isChatTimeValid) {
        // BELUM WAKTUNYA → MASUK CHAT TAPI READ-ONLY / WAITING
        await roomRef.set({
          "status": "waiting_time",
          "updatedAt": FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      if (!mounted) return;

      // MASUK CHAT (CHATSCREEN YANG NENTUKAN AKTIF / READONLY)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChatRoomScreen(
            doctorId: widget.doctorId,
            doctorName: widget.doctorName,
            clientId: FirebaseAuth.instance.currentUser!.uid,
            roomId: widget.roomId,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }
}
//ini revisi