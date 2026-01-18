// lib/screens/owner/owner_data_diri_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// screens yang dipakai (sesuaikan path jika struktur foldermu berbeda)
import 'owner/owner_info_toko_screen.dart';
import './owner_instruksi_ktp_screen.dart';
//import 'owner/profile_toko.dart';

class OwnerDataDiriScreen extends StatefulWidget {
  // terima nilai awal (opsional) supaya bisa prefill dari ProfileEditScreen
  final String? initialName;
  final String? initialEmail;
  final String? initialLocalPhotoPath;

  const OwnerDataDiriScreen({
    Key? key,
    this.initialName,
    this.initialEmail,
    this.initialLocalPhotoPath,
  }) : super(key: key);

  @override
  State<OwnerDataDiriScreen> createState() => _OwnerDataDiriScreenState();
}

class _OwnerDataDiriScreenState extends State<OwnerDataDiriScreen> {
  static const Color _bg = Color(0xFFF6F4FC);
  static const Color _field = Color(0xFFE3E3E3);
  static const Color _text = Color(0xFF1F1F1F);
  static const Color _lilac = Color(0xFFBFA3FF);

  final _jenisUsahaC = TextEditingController();
  final _namaLengkapC = TextEditingController();
  final _nikC = TextEditingController();

  // optional local photo path (prefilled from ProfileEditScreen)
  String? _pickedProfileLocalPath;

  bool _setuju = false;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    // isi kontroller / photo path jika ada parameter awal
    if (widget.initialName != null && widget.initialName!.isNotEmpty) {
      _namaLengkapC.text = widget.initialName!;
    }
    if (widget.initialLocalPhotoPath != null &&
        widget.initialLocalPhotoPath!.isNotEmpty) {
      _pickedProfileLocalPath = widget.initialLocalPhotoPath;
    }
    // (kamu bisa juga mem-prefill email jika mau)
  }

  @override
  void dispose() {
    _jenisUsahaC.dispose();
    _namaLengkapC.dispose();
    _nikC.dispose();
    super.dispose();
  }

  bool get _isJenisValid => _jenisUsahaC.text.trim().isNotEmpty;
  bool get _isNamaValid => _namaLengkapC.text.trim().isNotEmpty;
  bool get _isNikValid => _nikC.text.trim().isNotEmpty;

  bool get _canSubmit =>
      _isJenisValid && _isNamaValid && _isNikValid && _setuju;

  Future<void> _goNext() async {
    setState(() {
      _showError = true;
    });

    if (!_canSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data dan setujui S&K.')),
      );
      return;
    }

    // 🔥 SIMPAN DATA DIRI OWNER (WAJIB UNTUK VERIFIKASI ADMIN)
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'nama': _namaLengkapC.text.trim(),
      'nik': _nikC.text.trim(),
      'jenisUsaha': _jenisUsahaC.text.trim(),
      'ownerStatus': 'pending',
      'activeMode': 'user',
      'ownerRequestedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Buka OwnerInfoTokoScreen dan tunggu hasilnya.
    final result = await Navigator.push<bool?>(
      context,
      MaterialPageRoute(builder: (_) => const OwnerInfoTokoScreen()),
    );

    if (!mounted) return;

    // Jika OwnerInfoTokoScreen mengembalikan true -> pindah ke ProfileToko (Toko Saya).
    if (result == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('Menunggu Verifikasi'),
          content: const Text(
            'Pendaftaran owner kamu sudah dikirim.\n'
            'Silakan tunggu persetujuan admin.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // tutup dialog
                Navigator.pop(context); // kembali ke halaman user
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: const Text(
          'Verifikasi',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            const Text(
              'Data Diri',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _text,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // tampilkan avatar profile (jika ada local path)
                    if (_pickedProfileLocalPath != null) ...[
                      Center(
                        child: CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              File(_pickedProfileLocalPath!).existsSync()
                              ? FileImage(File(_pickedProfileLocalPath!))
                                    as ImageProvider
                              : null,
                          child: File(_pickedProfileLocalPath!).existsSync()
                              ? null
                              : const Icon(Icons.person, size: 36),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Jenis Usaha
                    _label('Jenis Usaha'),
                    const SizedBox(height: 6),
                    _filledBox(
                      child: TextField(
                        controller: _jenisUsahaC,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 12.5),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: 'Contoh: skincare, kosmetik, dll',
                        ),
                      ),
                    ),
                    if (_showError && !_isJenisValid)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          '*wajib diisi',
                          style: TextStyle(fontSize: 11, color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 22),

                    // Foto KTP + tombol Instruksi
                    _label('Foto KTP'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            // TODO: upload foto KTP
                          },
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: _field,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: const Center(
                              child: Icon(Icons.add, size: 32),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _field,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const OwnerInstruksiKtpScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Instruksi >',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Nama Lengkap
                    _label('Nama Lengkap'),
                    const SizedBox(height: 6),
                    _filledBox(
                      child: TextField(
                        controller: _namaLengkapC,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    if (_showError && !_isNamaValid)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          '*wajib diisi',
                          style: TextStyle(fontSize: 11, color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 18),

                    // NIK
                    _label('NIK'),
                    const SizedBox(height: 6),
                    _filledBox(
                      child: TextField(
                        controller: _nikC,
                        onChanged: (_) => setState(() {}),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    if (_showError && !_isNikValid)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          '*wajib diisi',
                          style: TextStyle(fontSize: 11, color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 18),

                    // Syarat & Ketentuan
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: _setuju,
                          onChanged: (v) =>
                              setState(() => _setuju = v ?? false),
                          visualDensity: VisualDensity.compact,
                        ),
                        const Expanded(
                          child: Text(
                            'Saya Menyetujui Syarat & Ketentuan',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    if (_showError && !_setuju)
                      const Padding(
                        padding: EdgeInsets.only(left: 12, top: 2),
                        child: Text(
                          '*wajib dicentang',
                          style: TextStyle(fontSize: 11, color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 8),

                    const Text(
                      'Dengan melengkapi formulir ini, Penjual telah menyatakan bahwa :',
                      style: TextStyle(fontSize: 11, color: Colors.black87),
                    ),
                    const SizedBox(height: 6),
                    const _Bullet(
                      'Semua info yang anda berikan adalah akurat, valid, dan terbaru.',
                    ),
                    const _Bullet(
                      'Penjual memiliki izin dan kekuasaan penuh untuk menawarkan produk.',
                    ),
                    const _Bullet(
                      'Semua tindakan yang dilakukan oleh penjual telah sah.',
                    ),
                  ],
                ),
              ),
            ),

            // tombol lanjut
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _lilac,
                      elevation: 0,
                    ),
                    onPressed: _goNext,
                    child: const Text(
                      'Lanjut',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        color: _text,
        fontSize: 13,
      ),
    );
  }

  static Widget _filledBox({required Widget child}) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: _field,
        borderRadius: BorderRadius.circular(2),
      ),
      alignment: Alignment.centerLeft,
      child: child,
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 11)),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 11))),
        ],
      ),
    );
  }
}
