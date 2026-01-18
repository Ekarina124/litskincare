import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {

  @override
  void initState() {
    super.initState();
    _runDebug();    // 🔥 cek data saat masuk halaman
  }

  Future<void> _runDebug() async {
    final q = await FirebaseFirestore.instance
        .collection('users')
        .where('roles', arrayContains: 'dokter')
        .where('dokterData.statusVerifikasi', isEqualTo: 'pending')
        .get();

    print("========= DEBUG PANEL ADMIN =========");
    print("Jumlah pending: ${q.docs.length}");

    for (var d in q.docs) {
      print("UID: ${d.id}");
      print("STATUS: ${d['dokterData']?['statusVerifikasi']}");
      print("NAMA: ${d['dokterData']?['namaLengkap']}");
    }
    print("======================================");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC9A8F4),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Admin Panel",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [
          // ====== DEBUG UI ======
          Padding(
            padding: const EdgeInsets.all(16),
            child: FutureBuilder<QuerySnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .where('roles', arrayContains: 'dokter')
                  .where('dokterData.statusVerifikasi', isEqualTo: 'pending')
                  .get(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Text("Loading...");
                return Text(
                  "DEBUG: Dokter pending = ${snapshot.data!.docs.length}",
                  style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                );
              },
            ),
          ),

          // ====== GRID MENU (ANTI OVERFLOW) ======
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(20),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.95,
              children: [
                _item(
                  icon: Icons.verified,
                  title: "Verifikasi Dokter",
                  onTap: () => Navigator.pushNamed(
                      context, "/adminVerifikasiDokter"),
                ),
                _item(
                  icon: Icons.store,
                  title: "Verifikasi Owner",
                  onTap: () => Navigator.pushNamed(context, "/adminVerifikasiOwner"),
                ),
                _item(
                  icon: Icons.block,
                  title: "Blokir Akun",
                  onTap: () => Navigator.pushNamed(context, "/blokirAkun"),
                ),
                _item(
                  icon: Icons.flag,
                  title: "Laporan\nChat",
                  onTap: () => Navigator.pushNamed(context, "/laporanChat"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 40, color: Colors.deepPurple),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

