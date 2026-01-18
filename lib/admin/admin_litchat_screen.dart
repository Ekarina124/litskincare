import 'package:flutter/material.dart';
//import 'package:cloud_firestore/cloud_firestore.dart';

class AdminLitChatScreen extends StatelessWidget {
  const AdminLitChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),
      appBar: AppBar(
        title: const Text("LitChat Admin Panel"),
        backgroundColor: const Color(0xFFC9A8F4),
        centerTitle: true,
      ),

      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(20),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          _menuCard(
            icon: Icons.verified_user,
            title: "Verifikasi Dokter",
            onTap: () => Navigator.pushNamed(context, "/verifikasiDokter"),
          ),
          _menuCard(
            icon: Icons.people,
            title: "Data Dokter",
            onTap: () => Navigator.pushNamed(context, "/dataDokter"),
          ),
          _menuCard(
            icon: Icons.flag,
            title: "Laporan Chat",
            onTap: () => Navigator.pushNamed(context, "/laporanChat"),
          ),
          _menuCard(
            icon: Icons.medical_services,
            title: "Kategori & Tarif",
            onTap: () => Navigator.pushNamed(context, "/kategoriLayanan"),
          ),
          _menuCard(
            icon: Icons.block,
            title: "Blokir User/Dokter",
            onTap: () => Navigator.pushNamed(context, "/blokirAkun"),
          ),
        ],
      ),
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Card(
        color: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 45, color: Colors.deepPurple),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
