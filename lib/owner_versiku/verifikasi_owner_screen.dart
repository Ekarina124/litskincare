import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class VerifikasiOwnerScreen extends StatefulWidget {
  const VerifikasiOwnerScreen({super.key});

  @override
  State<VerifikasiOwnerScreen> createState() => _VerifikasiOwnerScreenState();
}

class _VerifikasiOwnerScreenState extends State<VerifikasiOwnerScreen> {
  final _jenisUsahaC = TextEditingController();
  final _namaLengkapC = TextEditingController();
  final _nikC = TextEditingController();
  final _namaTokoC = TextEditingController();
  final _alamatC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();

  bool _menyetujui = false;
  bool _loading = false;
  File? _fotoKtp;

  // ambil gambar
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      setState(() => _fotoKtp = File(picked.path));
    }
  }

  // upload ke Firebase Storage
  Future<String?> _uploadKtp(String uid) async {
    if (_fotoKtp == null) return null;
    final ref = FirebaseStorage.instance.ref().child('owner_ktp').child('$uid.jpg');
    await ref.putFile(_fotoKtp!);
    return await ref.getDownloadURL();
  }

  // simpan ke Firestore
  Future<void> _simpanData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_jenisUsahaC.text.isEmpty ||
        _namaLengkapC.text.isEmpty ||
        _nikC.text.isEmpty ||
        _namaTokoC.text.isEmpty ||
        _alamatC.text.isEmpty ||
        !_menyetujui) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data dan centang persetujuan!')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final fotoUrl = await _uploadKtp(user.uid);

      final docSnap = await docRef.get();
      List<String> roles = [];
      if (docSnap.exists) {
        final data = docSnap.data()!;
        roles = List<String>.from(data['roles'] ?? []);
      }

      // tambahkan role owner kalau belum ada
      if (!roles.contains('owner')) {
        roles.add('owner');
      }

      await docRef.set({
        'roles': roles,
        'ownerData': {
          'jenisUsaha': _jenisUsahaC.text.trim(),
          'namaLengkap': _namaLengkapC.text.trim(),
          'nik': _nikC.text.trim(),
          'namaToko': _namaTokoC.text.trim(),
          'alamat': _alamatC.text.trim(),
          'email': _emailC.text.trim(),
          'phone': _phoneC.text.trim(),
          'fotoKtp': fotoUrl ?? '',
          'statusVerifikasi': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data verifikasi owner berhasil dikirim!')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F4FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Verifikasi',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: _loading ? null : _simpanData,
            child: const Text(
              'Simpan',
              style: TextStyle(color: Colors.teal, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Data Diri',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _FieldLabel('Jenis Usaha'),
            _FilledField(controller: _jenisUsahaC, hint: 'skincare, kosmetik, dan lainnya'),
            const SizedBox(height: 14),
            const _FieldLabel('Foto KTP'),
            Row(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDAD7E0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _fotoKtp == null
                        ? const Icon(Icons.add, size: 32, color: Colors.black54)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(_fotoKtp!, fit: BoxFit.cover),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 70,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDAD7E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text('Instruksi >', style: TextStyle(color: Colors.black54)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Nama Lengkap'),
            _FilledField(controller: _namaLengkapC),
            const SizedBox(height: 14),
            const _FieldLabel('NIK'),
            _FilledField(controller: _nikC),
            const SizedBox(height: 14),
            Row(
              children: [
                Checkbox(
                  value: _menyetujui,
                  onChanged: (val) => setState(() => _menyetujui = val ?? false),
                ),
                const Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'Saya Menyetujui ',
                      children: [
                        TextSpan(
                          text: 'Syarat & Ketentuan',
                          style: TextStyle(color: Colors.green),
                        ),
                      ],
                      style: TextStyle(color: Colors.black87),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Dengan melengkapi formulir ini, Penjual telah menyatakan bahwa:\n'
              '• Semua info yang anda berikan adalah akurat dan valid.\n'
              '• Penjual memiliki izin sesuai hukum untuk menjual produknya.\n'
              '• Semua tindakan yang dilakukan penjual adalah sah.',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: _loading ? null : _simpanData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  _loading ? 'Menyimpan...' : 'Lanjut',
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======= Widget bantu =======
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
    );
  }
}

class _FilledField extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  const _FilledField({required this.controller, this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFDAD7E0),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
