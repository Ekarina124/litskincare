import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../doctor/perjanjian_dokter_screen.dart';
import '../doctor/verifikasi_dokter_screen.dart';
import 'owner_data_diri_screen.dart';
//import 'owner/owner_info_toko_screen.dart';
import 'owner/profile_toko.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  static const Color bg = Color(0xFFF6F4FC);
  static const Color fieldFill = Color(0xFFE9E8ED);

  final _nameC = TextEditingController();
  final _genderC = TextEditingController();
  final _phoneC = TextEditingController();
  final _emailC = TextEditingController();
  String? _addressText;
  String? _photoUrl;
  File? _pickedImage;

  bool _saving = false;
  bool _uploadingPhoto = false;
  String _currentRole = "user";
  String _ownerStatus = 'none';


  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!snap.exists) return;

    final data = snap.data()!;
    setState(() {
      _nameC.text = data['nama'] ?? user.displayName ?? '';
      _genderC.text = data['jenisKelamin'] ?? '';
      _phoneC.text = data['noTelepon'] ?? '';
      _emailC.text = data['email'] ?? user.email ?? '';
      _addressText = data['alamat'] ?? '';
      _photoUrl = data['fotoProfil'] ?? '';
      _currentRole = data['role'] ?? 'user';
      _ownerStatus = data['ownerStatus'] ?? 'none';
    });
  }

  Future<String?> _uploadPhoto(User user) async {
    try {
      if (_pickedImage == null) return _photoUrl;

      setState(() => _uploadingPhoto = true);

      final ref = FirebaseStorage.instance.ref().child(
        'profile_images/${user.uid}.jpg',
      );

      await ref.putFile(_pickedImage!);
      return await ref.getDownloadURL();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Upload gagal: $e")));
      return null;
    } finally {
      setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _saving = true);

    try {
      String? finalPhoto = _photoUrl;

      if (_pickedImage != null) {
        final uploaded = await _uploadPhoto(user);
        if (uploaded != null) finalPhoto = uploaded;
      }

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'nama': _nameC.text.trim(),
        'jenisKelamin': _genderC.text.trim(),
        'noTelepon': _phoneC.text.trim(),
        'email': _emailC.text.trim(),
        'alamat': _addressText ?? '',
        'fotoProfil': finalPhoto ?? '',
        'role': _currentRole,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await user.updateDisplayName(_nameC.text.trim());
      await user.reload();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Profil diperbarui!")));

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _pickImage(ImageSource src) async {
    final picked = await ImagePicker().pickImage(source: src, imageQuality: 70);

    if (picked != null) {
      setState(() => _pickedImage = File(picked.path));
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Kamera"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Galeri"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_photoUrl != null && _photoUrl!.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.redAccent),
                title: const Text(
                  "Hapus Foto",
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _pickedImage = null;
                    _photoUrl = '';
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  //                FIXED: DAFTAR MENJADI DOKTER
  // ============================================================

  Future<void> _showDaftarMenjadiDialog() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Konfirmasi",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              "Anda ingin mendaftar menjadi:",
              style: TextStyle(fontSize: 14.5),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);

                      final uid = FirebaseAuth.instance.currentUser!.uid;

                      final snap = await FirebaseFirestore.instance
                          .collection("users")
                          .doc(uid)
                          .get();

                      final status = snap.data()?["dokterStatus"];

                      if (status == "pending") {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VerifikasiDokterScreen(),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PerjanjianDokterScreen(),
                          ),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF9B8AFB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          "Profesional/\nSpesialis",
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Icon(Icons.medical_information, size: 28),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);

                      final uid = FirebaseAuth.instance.currentUser!.uid;

                      final snap = await FirebaseFirestore.instance
                          .collection("users")
                          .doc(uid)
                          .get();

                      final ownerStatus = snap.data()?["ownerStatus"] ?? "none";

                      // 🔹 MASIH MENUNGGU VERIFIKASI
                      if (ownerStatus == "pending") {
                        showDialog(
                          context: context,
                          builder: (_) => const AlertDialog(
                            title: Text("Menunggu Verifikasi"),
                            content: Text(
                              "Pendaftaran owner kamu sedang ditinjau oleh admin.",
                            ),
                          ),
                        );
                        return;
                      }

                      // 🔹 SUDAH DISETUJUI → LANGSUNG KE OWNER
                      if (ownerStatus == "approved") {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileToko(),
                          ),
                          (route) => false,
                        );
                        return;
                      }

                      // 🔹 BELUM DAFTAR → FORM
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OwnerDataDiriScreen(),
                        ),
                      );
                    },

                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF9B8AFB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Column(
                      children: [
                        Text("Owner\nToko", textAlign: TextAlign.center),
                        SizedBox(height: 8),
                        Icon(Icons.storefront, size: 28),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSwitchToOwnerDialog() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Apakah Anda ingin beralih menjadi owner?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Tidak"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Ya"),
          ),
        ],
      ),
    );

    if (yes == true && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileToko()),
      );
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _logoutDialog() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Keluar dari akun?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Tidak"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Ya"),
          ),
        ],
      ),
    );

    if (yes == true) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, "/signin", (_) => false);
    }
  }

  // ============================================================
  // UI — TIDAK DIUBAH
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final bool isOwnerApproved = _ownerStatus == 'approved';
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ubah profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(
              _saving ? "..." : "Simpan",
              style: const TextStyle(
                color: Color(0xFF2E9242),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: const Color(0xFFD0B3F3),
                          backgroundImage: _pickedImage != null
                              ? FileImage(_pickedImage!)
                              : (_photoUrl != null && _photoUrl!.isNotEmpty
                                        ? NetworkImage(_photoUrl!)
                                        : null)
                                    as ImageProvider?,
                          child:
                              (_pickedImage == null &&
                                  (_photoUrl == null || _photoUrl!.isEmpty))
                              ? const Icon(
                                  Icons.person,
                                  size: 42,
                                  color: Colors.black,
                                )
                              : null,
                        ),
                        if (_uploadingPhoto)
                          const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: _showPhotoOptions,
                      child: const Text(
                        "Pilih foto",
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                SizedBox(
                  width: 120,
                  child: TextButton.icon(
                    onPressed: () async {
                      final uid = FirebaseAuth.instance.currentUser?.uid;
                      if (uid == null) return;

                      final snap = await FirebaseFirestore.instance
                          .collection('users')
                          .doc(uid)
                          .get();

                      final role = snap.data()?['role'] ?? 'user';
                      final ownerStatus = snap.data()?['ownerStatus'] ?? 'none';

                      if (role == 'user' && ownerStatus == 'approved') {
                        _showSwitchToOwnerDialog(); // owner
                      } else {
                        _showDaftarMenjadiDialog(); // user biasa
                      }
                    },

                    icon: Icon(
                      isOwnerApproved ? Icons.storefront : Icons.chair_alt,
                      color: isOwnerApproved ? Colors.deepPurple : Colors.red,
                      size: 22,
                    ),

                    label: Text(
                      isOwnerApproved ? "BERALIH\nKE OWNER" : "DAFTAR\nMENJADI",
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        color: isOwnerApproved ? Colors.deepPurple : Colors.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const _FieldLabel('Nama'),
            _FilledField(controller: _nameC),
            const SizedBox(height: 14),

            const _FieldLabel('Jenis Kelamin'),
            _FilledField(controller: _genderC, hint: "Pria/Wanita"),
            const SizedBox(height: 14),

            const _FieldLabel('No. Telepon'),
            _FilledField(
              controller: _phoneC,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),

            const _FieldLabel('Email'),
            _FilledField(
              controller: _emailC,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 14),

            // ==========================================
            // 🔥 TOMBOL UNTUK PINDAH KE EDIT PASSWORD
            // ==========================================
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, "/editPassword"),
              icon: const Icon(Icons.lock_outline, color: Colors.deepPurple),
              label: const Text(
                "Ubah Password",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.deepPurple,
                ),
              ),
            ),
            const SizedBox(height: 14),

            const _FieldLabel('Alamat'),
            InkWell(
              onTap: () => Navigator.pushNamed(context, "/addressList"),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: fieldFill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        (_addressText == null || _addressText!.isEmpty)
                            ? "Alamat"
                            : _addressText!,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: (_addressText == null || _addressText!.isEmpty)
                              ? Colors.black54
                              : Colors.black87,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 26),

            Center(
              child: TextButton(
                onPressed: _logoutDialog,
                child: const Text(
                  "Logout",
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }
}

class _FilledField extends StatelessWidget {
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? hint;

  const _FilledField({required this.controller, this.keyboardType, this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: _ProfileEditScreenState.fieldFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
