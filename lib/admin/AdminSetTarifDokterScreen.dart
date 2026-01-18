import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSetTarifDokterScreen extends StatefulWidget {
  final String doctorId;
  final String doctorName;

  const AdminSetTarifDokterScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  State<AdminSetTarifDokterScreen> createState() => _AdminSetTarifDokterScreenState();
}

class _AdminSetTarifDokterScreenState extends State<AdminSetTarifDokterScreen> {
  final TextEditingController _tarifC = TextEditingController();
  bool _saving = false;

  Future<void> _saveTarif() async {
    if (_tarifC.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Isi tarif terlebih dahulu")),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.doctorId)
          .update({
        "tarifKonsultasi": int.tryParse(_tarifC.text.trim()) ?? 0,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tarif berhasil disimpan!")),
      );

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menyimpan: $e")),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC9A8F4),
        centerTitle: true,
        title: Text(
          "Tarif – ${widget.doctorName}",
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Masukkan Tarif Konsultasi",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _tarifC,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: "Rp ",
                filled: true,
                fillColor: Colors.white,
                hintText: "Contoh: 25000",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _saveTarif,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  _saving ? "Menyimpan..." : "Simpan Tarif",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
