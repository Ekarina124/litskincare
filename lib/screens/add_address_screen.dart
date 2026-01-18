import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final _nameC = TextEditingController();
  final _phoneC = TextEditingController();
  final _addressC = TextEditingController();

  bool _isPrimary = false;
  bool _saving = false;

  Future<void> _saveAddress() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User belum login.")),
      );
      return;
    }

    if (_nameC.text.isEmpty ||
        _phoneC.text.isEmpty ||
        _addressC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi!")),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final addressData = {
        "nama": _nameC.text.trim(),
        "telepon": _phoneC.text.trim(),
        "alamat": _addressC.text.trim(),
        "utama": _isPrimary,
        "createdAt": FieldValue.serverTimestamp(),
      };

      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('addresses');

      // Jika alamat utama → hapus utama pada alamat lain
      if (_isPrimary) {
        final allAddress = await userRef.get();
        for (final doc in allAddress.docs) {
          await doc.reference.update({"utama": false});
        }
      }

      await userRef.add(addressData);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Alamat berhasil disimpan!")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Gagal menyimpan alamat: $e")));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(          // ⭐ Anti font besar HP user
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: LayoutBuilder(     // ⭐ Biar responsif sesuai ukuran device
        builder: (context, constraints) {
          final maxW = constraints.maxWidth;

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
                "Alamat Baru",
                style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w600),
              ),
              actions: [
                TextButton(
                  onPressed: _saving ? null : _saveAddress,
                  child: Text(
                    _saving ? "Menyimpan..." : "Simpan",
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
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Alamat",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // FORM NAMA
                  TextField(
                    controller: _nameC,
                    decoration: const InputDecoration(
                      labelText: "Nama Lengkap",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // FORM TELEPON
                  TextField(
                    controller: _phoneC,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Nomor Telepon",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // FORM ALAMAT
                  TextField(
                    controller: _addressC,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: "Alamat Lengkap",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SWITCH ALAMAT UTAMA (dibuat responsif)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Atur sebagai Alamat Utama",
                        style: TextStyle(fontSize: 15),
                      ),
                      Switch(
                        value: _isPrimary,
                        activeColor: Colors.deepPurple,
                        onChanged: (val) {
                          setState(() => _isPrimary = val);
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: maxW * 0.1), // ⭐ Jarak adaptif
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
