import 'package:flutter/material.dart';
import 'schedule_picker.dart'; // pastikan ini file ScheduleFrame TERBARU

class DokterModalCard extends StatelessWidget {
  const DokterModalCard({
    super.key,
    required this.parentContext,
    required this.doctorId,
    required this.imagePath,
    required this.nama,
    required this.spesialis,
    required this.harga,
    required this.alumnus,
    required this.praktikDi,
    required this.noSTR,
    required this.noSIP,
  });

  final BuildContext parentContext;
  final String doctorId;

  final String imagePath;
  final String nama;
  final String spesialis;
  final int harga;

  final String alumnus;
  final String praktikDi;
  final String noSTR;
  final String noSIP;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Material(
              color: const Color(0xFFEAE7EF),
              borderRadius: BorderRadius.circular(12),
              elevation: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ================= TOP BAR =================
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: Row(
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.arrow_back, size: 22),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Spacer(),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.share, size: 22),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),

                    // ================= FOTO =================
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: AspectRatio(
                          aspectRatio: 4 / 3,
                          child: imagePath.isNotEmpty
                              ? Image.network(
                                  imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.person, size: 80),
                                )
                              : const Icon(Icons.person, size: 80),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ================= NAMA & SPESIALIS =================
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            spesialis,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ================= HARGA =================
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Rp ${formatRupiah(harga)}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ================= INFO DETAIL =================
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoItem("Alumnus", alumnus),
                          _infoItem("Praktik di", praktikDi),
                          _infoItem("No. STR", noSTR),
                          _infoItem("No. SIP", noSIP),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ================= BUTTON CHAT =================
                    SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF3B30),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(12),
                            ),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          Future.delayed(const Duration(milliseconds: 150), () {
                            Navigator.push(
                              parentContext,
                              MaterialPageRoute(
                                builder: (_) => ScheduleFrame(
                                  doctorId: doctorId,
                                  doctorName: nama,
                                  price: harga,
                                ),
                              ),
                            );
                          });
                        },
                        child: const Text(
                          "Chat",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= INFO ROW =================
  Widget _infoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 2),
          Text(
            value.isNotEmpty ? value : "-",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ============================
// FORMAT RUPIAH (AMAN, TANPA WARNING)
// ============================
String formatRupiah(int n) {
  final s = n.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if ((s.length - i) % 3 == 0 && i != 0) {
      buffer.write('.');
    }
    buffer.write(s[i]);
  }
  return buffer.toString();
}
