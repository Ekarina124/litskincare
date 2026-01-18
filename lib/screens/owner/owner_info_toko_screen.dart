// lib/screens/owner/owner_info_toko_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/store_profile_provider.dart';

class OwnerInfoTokoScreen extends StatefulWidget {
  const OwnerInfoTokoScreen({super.key});

  @override
  State<OwnerInfoTokoScreen> createState() => _OwnerInfoTokoScreenState();
}

class _OwnerInfoTokoScreenState extends State<OwnerInfoTokoScreen> {
  static const Color _bg = Color(0xFFF6F4FC);
  static const Color _field = Color(0xFFE3E3E3);

  final _namaTokoC = TextEditingController();
  final _alamatC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();

  File? _pickedPhoto;
  final ImagePicker _picker = ImagePicker();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = context.read<StoreProfileProvider>();
    _namaTokoC.text = store.name;
    _emailC.text = store.email;
    try {
      final phone = (store as dynamic).phone;
      if (phone != null) _phoneC.text = phone.toString();
    } catch (_) {}
    _alamatC.text = store.address;
  }

  @override
  void dispose() {
    _namaTokoC.dispose();
    _alamatC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final XFile? xfile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (xfile == null) return;
      setState(() { _pickedPhoto = File(xfile.path); });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memilih foto: $e')));
    }
  }

  Future<void> _save() async {
    final store = context.read<StoreProfileProvider>();

    // update provider state
    store.updateStoreProfile(
      name: _namaTokoC.text.trim(),
      email: _emailC.text.trim(),
      phone: _phoneC.text.trim(),
      address: _alamatC.text.trim(),
    );

    // optional: upload photo
    if (_pickedPhoto != null) {
      try {
        final url = await store.uploadPhoto(_pickedPhoto!);
        if (url == null || url.isEmpty) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal upload foto toko')));
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saat upload foto: $e')));
      }
    }

    final ok = await store.saveToFirestore();
    if (!mounted) return;

    if (ok) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('storeId', store.id);
      } catch (e) {
        debugPrint('Gagal menyimpan storeId di prefs: $e');
      }

      // ✅ SET OWNER PENDING (BUKAN ROLE)
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        'ownerStatus': 'pending',
        'ownerStoreId': store.id,
        'ownerRequestedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Informasi toko dikirim ke admin')),
        );
      }

      // kembali ke halaman sebelumnya (OwnerDataDiriScreen)
      Navigator.pop(context, true);
    }else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan informasi toko')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProfileProvider>();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context, false),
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
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Simpan', style: TextStyle(color: Color(0xFF1CA3A8), fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 4),
            const Center(child: Text('Informasi Toko', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.black87))),
            const SizedBox(height: 18),

            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.white,
                  backgroundImage: _pickedPhoto != null ? FileImage(_pickedPhoto!) as ImageProvider
                      : (store.photoUrl.isNotEmpty ? NetworkImage(store.photoUrl) : null),
                  child: (_pickedPhoto == null && store.photoUrl.isEmpty)
                      ? const Icon(Icons.camera_alt_outlined, size: 28, color: Colors.black38)
                      : null,
                ),
              ),
            ),

            const SizedBox(height: 12),
            const Center(child: Text('Ketuk untuk mengganti foto toko (opsional)')),
            const SizedBox(height: 20),

            _label('Nama Toko'),
            const SizedBox(height: 6),
            _fieldBox(child: TextField(controller: _namaTokoC, decoration: const InputDecoration(border: InputBorder.none, isDense: true))),

            const SizedBox(height: 18),
            _label('Alamat & Jasa Pengiriman'),
            const SizedBox(height: 6),
            InkWell(onTap: _openAlamatDanJasaSheet, child: _fieldBox(child: Row(children: [
              Expanded(child: Text(_alamatC.text.isEmpty ? '' : _alamatC.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Colors.black87))),
              const Icon(Icons.chevron_right, size: 18),
            ]))),
            const SizedBox(height: 6),
            const Text('masukan alamat toko dan pilih jasa pengiriman yang tersedia', style: TextStyle(fontSize: 11, color: Colors.black54)),
            const SizedBox(height: 22),

            const Text('Email', style: TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
            const SizedBox(height: 6),
            _fieldBox(child: TextField(controller: _emailC, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(border: InputBorder.none, isDense: true))),

            const SizedBox(height: 18),
            const Text('Phone Number', style: TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
            const SizedBox(height: 6),
            _fieldBox(child: TextField(controller: _phoneC, keyboardType: TextInputType.phone, decoration: const InputDecoration(border: InputBorder.none, isDense: true))),
          ]),
        ),
      ),
    );
  }

  void _openAlamatDanJasaSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(color: _bg, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconButton(padding: EdgeInsets.zero, icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.pop(ctx)),
                const SizedBox(width: 4),
                const Text('Pengaturan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 12),
              _label('Alamat Toko'),
              const SizedBox(height: 6),
              _fieldBox(child: TextField(controller: _alamatC, maxLines: 1, decoration: const InputDecoration(isDense: true, border: InputBorder.none), onChanged: (_) { setState(() {}); })),
              const SizedBox(height: 20),
              _label('Jasa Kirim'),
              const SizedBox(height: 6),
              InkWell(onTap: () { Navigator.pop(ctx); _openJasaKirimSheet(); }, child: _fieldBox(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [Text('Atur jasa kirim', style: TextStyle(fontSize: 13, color: Colors.black87)), Icon(Icons.chevron_right, size: 18)]))),
            ]),
          ),
        );
      },
    );
  }

  void _openJasaKirimSheet() {
    bool spxStandard = false;
    bool jneReguler = false;
    bool sicepatReg = false;
    bool spxHemat = false;
    bool jntCargo = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheetState) {
          return Container(
            decoration: const BoxDecoration(color: _bg, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: SafeArea(
              top: false,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  IconButton(padding: EdgeInsets.zero, icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.pop(ctx)),
                  const SizedBox(width: 4),
                  const Text('Jasa Kirim', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Simpan', style: TextStyle(color: Color(0xFF1CA3A8), fontWeight: FontWeight.w700))),
                ]),
                const SizedBox(height: 12),
                const Text('Reguler', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                const Text('Pengiriman dengan durasi 2–7 hari tergantung lokasi tujuan', style: TextStyle(fontSize: 11, color: Colors.black54)),
                const SizedBox(height: 10),
                _jasaRow(label: 'SPX Standard', value: spxStandard, onChanged: (v) => setSheetState(() => spxStandard = v)),
                _jasaRow(label: 'JNE Reguler', value: jneReguler, onChanged: (v) => setSheetState(() => jneReguler = v)),
                _jasaRow(label: 'SiCepat REG', value: sicepatReg, onChanged: (v) => setSheetState(() => sicepatReg = v)),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                const Text('Hemat Cargo', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                const Text('pengiriman ekonomis dengan durasi 2–14 hari tergantung lokasi tujuan', style: TextStyle(fontSize: 11, color: Colors.black54)),
                const SizedBox(height: 10),
                _jasaRow(label: 'SPX Hemat', value: spxHemat, onChanged: (v) => setSheetState(() => spxHemat = v)),
                _jasaRow(label: 'J&T Cargo', value: jntCargo, onChanged: (v) => setSheetState(() => jntCargo = v)),
              ]),
            ),
          );
        });
      },
    );
  }

  static Widget _label(String text) {
    return Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87));
  }

  static Widget _fieldBox({required Widget child}) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: _field, borderRadius: BorderRadius.circular(2)),
      alignment: Alignment.centerLeft,
      child: child,
    );
  }

  Widget _jasaRow({ required String label, required bool value, required ValueChanged<bool> onChanged }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.black87)),
        Switch(value: value, onChanged: onChanged),
      ]),
    );
  }
}