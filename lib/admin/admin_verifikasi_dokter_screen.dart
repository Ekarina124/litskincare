import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminVerifikasiDokterScreen extends StatefulWidget {
  const AdminVerifikasiDokterScreen({super.key});

  @override
  State<AdminVerifikasiDokterScreen> createState() =>
      _AdminVerifikasiDokterScreenState();
}

class _AdminVerifikasiDokterScreenState
    extends State<AdminVerifikasiDokterScreen> {
  bool showPending = true;
  final _fire = FirebaseFirestore.instance;

  Stream<QuerySnapshot> _pendingStream() {
    return _fire
        .collection('users')
        .where('roles', arrayContains: 'dokter')
        .where('dokterData.statusVerifikasi', isEqualTo: 'pending')
        .snapshots();
  }

  Stream<QuerySnapshot> _approvedStream() {
    return _fire
        .collection('users')
        .where('roles', arrayContains: 'dokter')
        .where('dokterData.statusVerifikasi', isEqualTo: 'approved')
        .snapshots();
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
          "Verifikasi Dokter (Admin)",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            _buildTabs(),

            const SizedBox(height: 12),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: showPending ? _pendingStream() : _approvedStream(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snap.hasData || snap.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        showPending
                            ? "Tidak ada dokter menunggu verifikasi"
                            : "Tidak ada dokter disetujui",
                        style:
                            const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }

                  final docs = snap.data!.docs;

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final d = docs[i].data() as Map<String, dynamic>;
                      final id = docs[i].id;
                      final dokter = d['dokterData'] ?? {};

                      final fotoList = dokter['fotoDokumen'];
                      String? fotoUrl;
                      if (fotoList is List && fotoList.isNotEmpty) {
                        fotoUrl = fotoList[0] == "no-image"
                            ? null
                            : fotoList[0];
                      }

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundImage: (fotoUrl != null &&
                                      fotoUrl.isNotEmpty)
                                  ? NetworkImage(fotoUrl)
                                  : const AssetImage(
                                      "assets/images/doctor.png")
                                      as ImageProvider,
                            ),
                            const SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dokter['namaLengkap'] ??
                                        d['nama'] ??
                                        "Tanpa Nama",
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    dokter['spesialis'] ??
                                        d['spesialis'] ??
                                        "-",
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 8),
                                  Text("SIP: ${dokter['sip'] ?? '-'}"),
                                  Text("STR: ${dokter['noSTR'] ?? '-'}"),
                                  Text("Praktik: ${dokter['praktikDi'] ?? '-'}"),

                                  if (!showPending) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      "Tarif: Rp ${d['tarif'] ?? 0}",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ]
                                ],
                              ),
                            ),

                            Column(
                              children: [
                                if (showPending) ...[
                                  ElevatedButton(
                                    onPressed: () =>
                                        _approveDoctor(id, dokter),
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green),
                                    child: const Text("Setujui",
                                        style:
                                            TextStyle(color: Colors.white)),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: () => _rejectDoctor(id),
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red),
                                    child: const Text("Tolak",
                                        style:
                                            TextStyle(color: Colors.white)),
                                  ),
                                ] else ...[
                                  ElevatedButton(
                                    onPressed: () =>
                                        _aturTarifDialog(context, id, d),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF7E57C2),
                                    ),
                                    child: const Text("Atur Tarif",
                                        style:
                                            TextStyle(color: Colors.white)),
                                  ),
                                ]
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===============================
  // TAB BUTTON
  // ===============================
  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _tabButton("Pending", showPending, () {
            setState(() => showPending = true);
          }),
          const SizedBox(width: 10),
          _tabButton("Approved", !showPending, () {
            setState(() => showPending = false);
          }),
        ],
      ),
    );
  }

  Widget _tabButton(String text, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFC9A8F4) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.purple.shade200),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.black : Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ===============================
  // APPROVE
  // ===============================
  Future<void> _approveDoctor(String id, Map<String, dynamic> dokter) async {
    await _fire.collection('users').doc(id).update({
      "roles": ["dokter"],
      "role": "dokter",
      "verified": true,
      "dokterStatus": "approved",
      "dokterData.statusVerifikasi": "approved",

      "nama": dokter["namaLengkap"] ?? "",
      "spesialis": dokter["spesialis"] ?? "",
      "noSTR": dokter["noSTR"] ?? "",
      "sip": dokter["sip"] ?? "",
      "praktikDi": dokter["praktikDi"] ?? "",
      "fotoProfil": (dokter["fotoDokumen"] is List &&
              dokter["fotoDokumen"].isNotEmpty &&
              dokter["fotoDokumen"][0] != "no-image")
          ? dokter["fotoDokumen"][0]
          : "",

      "tarif": 0,
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Dokter disetujui")),
    );
  }

  // ===============================
  // REJECT
  // ===============================
  Future<void> _rejectDoctor(String id) async {
    await _fire.collection('users').doc(id).update({
      "dokterStatus": "rejected",
      "dokterData.statusVerifikasi": "rejected",
      "verified": false,
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Dokter ditolak")),
    );
  }

  // ===============================
  // ATUR TARIF
  // ===============================
  void _aturTarifDialog(
      BuildContext context, String id, Map<String, dynamic> data) {
    final controller =
        TextEditingController(text: "${data['tarif'] ?? 0}");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        title: const Text("Atur Tarif Dokter"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Tarif konsultasi (Rp)",
            hintText: "Misal: 30000",
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              final nilai = int.tryParse(controller.text.trim()) ?? 0;

              await _fire.collection('users').doc(id).update({
                "tarif": nilai,
                "adminKeuntungan": (nilai * 0.30).toInt(),
                "dokterPendapatan": (nilai * 0.70).toInt(),
              });

              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Tarif berhasil disimpan")));
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}
