import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class VerifikasiDokterScreen extends StatefulWidget {
  const VerifikasiDokterScreen({super.key});

  @override
  State<VerifikasiDokterScreen> createState() => _VerifikasiDokterScreenState();
}

class _VerifikasiDokterScreenState extends State<VerifikasiDokterScreen> {
  final _namaC = TextEditingController();
  final _sipC = TextEditingController();
  final _noSTRC = TextEditingController();
  final _spesialisC = TextEditingController();
  final _alumnusC = TextEditingController();
  final _praktikC = TextEditingController();

  List<File> _dokumenImages = [];
  List<String> _dokumenUrlsLama = [];

  bool _loading = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _loadExisting();
    _listenStatus();
  }

  // ======================================================
  // LOAD EXISTING DATA
  // ======================================================
  Future<void> _loadExisting() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!snap.exists) return;

    final data = snap.data()!;
    final dokter = data["dokterData"];

    if (dokter != null) {
      _namaC.text = dokter["namaLengkap"] ?? "";
      _sipC.text = dokter["sip"] ?? "";
      _noSTRC.text = dokter["noSTR"] ?? "";
      _spesialisC.text = dokter["spesialis"] ?? "";
      _alumnusC.text = dokter["alumnus"] ?? "";
      _praktikC.text = dokter["praktikDi"] ?? "";

      if (dokter["fotoDokumen"] != null) {
        _dokumenUrlsLama = List<String>.from(dokter["fotoDokumen"]);
      }
    }
  }

  // ======================================================
  // LISTENER STATUS
  // ======================================================
  void _listenStatus() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .snapshots()
        .listen((snap) {
          if (!snap.exists) return;

          final data = snap.data()!;
          final root = data["dokterStatus"];
          final nested = data["dokterData"]?["statusVerifikasi"];

          final verif = root ?? nested ?? null;

          setState(() => _status = verif);

          if (verif == "approved" && data["verified"] == true) {
            _showApprovedPopup();
          }
        });
  }

  // ======================================================
  // POPUP APPROVED
  // ======================================================
  void _showApprovedPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Verifikasi Berhasil!",
          style: TextStyle(color: Colors.green),
        ),
        content: const Text("Akun dokter kamu telah disetujui."),
        actions: [
          TextButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(user.uid)
                    .update({"role": "dokter"});
              }
              Navigator.pushNamedAndRemoveUntil(
                context,
                "/homeDokter",
                (_) => false,
              );
            },
            child: const Text("OK", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // PICK IMAGE
  // ======================================================
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (picked != null) {
      setState(() => _dokumenImages.add(File(picked.path)));
    }
  }

  // ======================================================
  // UPLOAD FOTO
  // ======================================================
  Future<List<String>> _uploadImages(String uid) async {
    List<String> urls = [];

    for (int i = 0; i < _dokumenImages.length; i++) {
      final ref = FirebaseStorage.instance.ref().child(
        "dokter_dokumen/$uid-$i.jpg",
      );

      await ref.putFile(_dokumenImages[i]);
      urls.add(await ref.getDownloadURL());
    }

    return urls;
  }

  // ======================================================
  // SIMPAN DATA
  // ======================================================
  Future<void> _simpan() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_namaC.text.isEmpty ||
        _sipC.text.isEmpty ||
        _noSTRC.text.isEmpty ||
        _spesialisC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lengkapi semua data wajib.")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final uid = user.uid;
      final fotoBaru = await _uploadImages(uid);
      final finalFoto = [..._dokumenUrlsLama, ...fotoBaru];

      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        "role": "user",
        "roles": FieldValue.arrayUnion(["dokter"]), // PENTING!!!
        "verified": false,

        // ROOT STATUS
        "dokterStatus": "pending",

        // NESTED STATUS
        "dokterData": {
          "namaLengkap": _namaC.text.trim(),
          "sip": _sipC.text.trim(),
          "noSTR": _noSTRC.text.trim(),
          "spesialis": _spesialisC.text.trim(),
          "alumnus": _alumnusC.text.trim(),
          "praktikDi": _praktikC.text.trim(),
          "fotoDokumen": finalFoto,
          "statusVerifikasi": "pending",
          "createdAt": FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));

      setState(() => _status = "pending");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data berhasil dikirim. Menunggu admin..."),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _loading = false);
    }
  }

  // ======================================================
  // UI
  // ======================================================
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [_mainContent(), if (_status == "pending") _popupPending()],
    );
  }

  Widget _mainContent() {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F4FC),
        elevation: 0,
        title: const Text(
          "Informasi Akun & Profesionalisme",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _FieldLabel("Nama Lengkap"),
            _FilledField(controller: _namaC),
            const SizedBox(height: 14),

            const _FieldLabel("Informasi Lisensi / SIP"),
            _FilledField(controller: _sipC),
            const SizedBox(height: 14),

            const _FieldLabel("Nomor STR"),
            _FilledField(controller: _noSTRC),
            const SizedBox(height: 14),

            const _FieldLabel("Dokumen Identitas"),
            SizedBox(
              height: 80,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ..._dokumenUrlsLama.map((url) => _imageBox(url)),
                  ..._dokumenImages.asMap().entries.map(
                    (e) => _localImageBox(e.key, e.value),
                  ),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 70,
                      width: 70,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add, size: 26),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            const _FieldLabel("Spesialis"),
            _FilledField(controller: _spesialisC),

            const SizedBox(height: 14),
            const _FieldLabel("Alumnus"),
            _FilledField(controller: _alumnusC),

            const SizedBox(height: 14),
            const _FieldLabel("Praktik di"),
            _FilledField(controller: _praktikC),

            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: _loading ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 80,
                    vertical: 14,
                  ),
                ),
                child: Text(
                  _loading ? "Menyimpan..." : "Simpan",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageBox(String url) {
    return Container(
      height: 70,
      width: 70,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(url, fit: BoxFit.cover),
      ),
    );
  }

  Widget _localImageBox(int i, File file) {
    return Stack(
      children: [
        Container(
          height: 70,
          width: 70,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(file, fit: BoxFit.cover),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: GestureDetector(
            onTap: () => setState(() => _dokumenImages.removeAt(i)),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _popupPending() {
    return Stack(
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(color: Colors.black.withOpacity(0.35)),
        ),
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.symmetric(horizontal: 30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timelapse, size: 45, color: Colors.deepPurple),

                const SizedBox(height: 10),

                const Text(
                  "Menunggu Verifikasi Admin",
                  style: TextStyle(
                    fontSize: 16, // <<< dikecilkan
                    fontWeight: FontWeight.w600,
                    color: Colors.deepPurple,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Data kamu sudah dikirim.\nSilakan menunggu proses verifikasi.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14, // <<< dikecilkan
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => _status = null),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white, // <<< font putih
                        ),
                        child: const Text("Edit Data"),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // <<< kembali ke Profile
                          Navigator.pushNamedAndRemoveUntil(context, "/profilEdit", (_) => false);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white, // <<< font putih
                        ),
                        child: const Text("Tunggu Admin"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    );
  }
}

class _FilledField extends StatelessWidget {
  final TextEditingController controller;
  const _FilledField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFDAD7E0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
    );
  }
}
