import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VerifikasiOwnerDetailScreen extends StatelessWidget {
  final String userId;
  const VerifikasiOwnerDetailScreen({super.key, required this.userId});

  Future<void> _updateStatus(BuildContext context, String status) async {
    final data = {
      'ownerStatus': status,
      'verifiedAt': FieldValue.serverTimestamp(),
    };

    // 🔥 KUNCI UTAMA
    if (status == 'approved') {
      data['activeMode'] = 'owner';
    }

    if (status == 'rejected') {
      data['activeMode'] = 'user';
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .update(data);

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == 'approved' ? 'Owner disetujui' : 'Owner ditolak',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Owner")),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>?;

          if (data == null) {
            return const Center(child: Text('Data tidak ditemukan'));
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Nama : ${data['nama']}"),
                const SizedBox(height: 6),
                Text("Email : ${data['email']}"),
                const SizedBox(height: 12),

                if (data['ktpUrl'] != null && data['ktpUrl'] != '')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Foto KTP",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Image.network(data['ktpUrl'], height: 180),
                    ],
                  ),

                const Spacer(),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                        ),
                        onPressed: () => _updateStatus(context, 'rejected'),
                        child: const Text("TOLAK"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        onPressed: () => _updateStatus(context, 'approved'),
                        child: const Text("SETUJUI"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
