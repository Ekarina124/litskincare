import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'rules_before_chat.dart';

class DataTambahanScreen extends StatefulWidget {
  final String doctorId;
  final String doctorName;
  final String roomId;

  const DataTambahanScreen({
    super.key,
    required this.doctorName,
    required this.doctorId,
    required this.roomId,
  });

  @override
  State<DataTambahanScreen> createState() => _DataTambahanScreenState();
}

class _DataTambahanScreenState extends State<DataTambahanScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaCtrl = TextEditingController();
  final _tglCtrl = TextEditingController();
  final _usiaCtrl = TextEditingController();
  final _alergiCtrl = TextEditingController();
  final _kulitCtrl = TextEditingController();
  final _skincareCtrl = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _tglCtrl.dispose();
    _usiaCtrl.dispose();
    _alergiCtrl.dispose();
    _kulitCtrl.dispose();
    _skincareCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.0),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2ECFF),

        appBar: AppBar(
          backgroundColor: const Color(0xFFF2ECFF),
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.black),
          ),
          title: const Text(
            "Data Wajib Tambahan",
            style: TextStyle(color: Colors.black),
          ),
          actions: [
            TextButton(
              onPressed: _isSaving ? null : _saveData,
              child: const Text(
                "Save",
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          ],
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _field("Nama Lengkap", _namaCtrl,
                      hint: "Nama Lengkap (sesuai KTP)"),

                  _field("Tanggal Lahir", _tglCtrl,
                      hint: "Tanggal Lahir (dd/mm/yyyy)"),

                  _field("Usia", _usiaCtrl),

                  _field("Riwayat Alergi", _alergiCtrl),

                  _field("Jenis Kulit", _kulitCtrl,
                      hint: "Kering / Berminyak / Kombinasi / Sensitif"),

                  _field("Skincare Rutin Saat Ini", _skincareCtrl),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // FIELD BUILDER (UI TIDAK DIUBAH)
  // ==========================================================
  Widget _field(String label, TextEditingController ctrl, {String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 6),

          TextFormField(
            controller: ctrl,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? "Wajib diisi" : null,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Colors.black45,
                fontSize: 13,
              ),
              filled: true,
              fillColor: const Color(0xFFD9D9D9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SAVE DATA (LOGIKA FINAL SESUAI DISKUSI)
  // ==========================================================
  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final clientInfo = {
        "namaLengkap": _namaCtrl.text.trim(),
        "tanggalLahir": _tglCtrl.text.trim(),
        "usia": _usiaCtrl.text.trim(),
        "riwayatAlergi": _alergiCtrl.text.trim(),
        "jenisKulit": _kulitCtrl.text.trim(),
        "skincareRutin": _skincareCtrl.text.trim(),
      };

      // ================================
      // SIMPAN PROFIL USER (GLOBAL)
      // ================================
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        "clientInfo": clientInfo,
        "updatedAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // ================================
      // SIMPAN SNAPSHOT KE CHAT ROOM
      // ================================
      await FirebaseFirestore.instance
          .collection('chat_rooms')
          .doc(widget.roomId)
          .set({
        "clientInfo": clientInfo,
        "dataCompleted": true,
        "status": "waiting_time", // 🔥 TIDAK AKTIFKAN CHAT
        "updatedAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      // ================================
      // LANJUT KE RULES (BACA SAJA)
      // ================================
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RulesBeforeChat(
            doctorName: widget.doctorName,
            doctorId: widget.doctorId,
            roomId: widget.roomId,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menyimpan data")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
//INI REVISI