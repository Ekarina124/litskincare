import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DataTambahanViewScreen extends StatelessWidget {
  final String clientId;
  final String namaPasien;

  const DataTambahanViewScreen({
    super.key,
    required this.clientId,
    required this.namaPasien,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Data $namaPasien"),
        backgroundColor: Colors.purple.shade200,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("users")
            .doc(clientId)
            .get(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snap.data!;
          final info = data["clientInfo"];

          if (info == null) {
            return const Center(
              child: Text("Pasien ini belum mengisi data tambahan."),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _item("Nama Lengkap", info["namaLengkap"]),
              _item("Tanggal Lahir", info["tanggalLahir"]),
              _item("Usia", info["usia"]),
              _item("Riwayat Alergi", info["riwayatAlergi"]),
              _item("Jenis Kulit", info["jenisKulit"]),
              _item("Skincare Rutin", info["skincareRutin"]),
            ],
          );
        },
      ),
    );
  }

  Widget _item(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
