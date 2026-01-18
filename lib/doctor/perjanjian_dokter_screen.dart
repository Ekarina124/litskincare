import 'package:flutter/material.dart';
import 'verifikasi_dokter_screen.dart';

class PerjanjianDokterScreen extends StatefulWidget {
  const PerjanjianDokterScreen({super.key});

  @override
  State<PerjanjianDokterScreen> createState() =>
      _PerjanjianDokterScreenState();
}

class _PerjanjianDokterScreenState extends State<PerjanjianDokterScreen> {
  bool setuju = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC9A8F4),
        elevation: 0,
        title: const Text(
          "Perjanjian Dokter",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                      )
                    ],
                  ),

                  child: const Text(
                    """
📄 Syarat & Perjanjian Menjadi Dokter

1. Platform mengambil komisi 30% dari transaksi konsultasi.
2. Tarif ditentukan admin.
3. Dokumen harus valid.
4. Pendapatan masuk saldo aplikasi (withdraw).
5. Dilarang konsultasi di luar aplikasi.
6. Menjaga profesionalisme.
7. Platform hanya perantara.
8. Semua transaksi transparan.

Dengan melanjutkan, Anda menyetujui seluruh perjanjian ini.
                    """,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: setuju,
                  onChanged: (v) => setState(() => setuju = v!),
                ),
                const Expanded(
                  child: Text(
                    "Saya telah membaca & menyetujui seluruh perjanjian.",
                    style: TextStyle(fontSize: 13.5),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: setuju
                    ? () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VerifikasiDokterScreen(),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  "Setuju & Lanjutkan",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
