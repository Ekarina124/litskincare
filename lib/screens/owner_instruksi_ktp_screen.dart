// lib/screens/owner_instruksi_ktp_screen.dart
import 'package:flutter/material.dart';

class OwnerInstruksiKtpScreen extends StatelessWidget {
  const OwnerInstruksiKtpScreen({super.key});

  static const Color _bg = Color(0xFFF6F4FC);
  static const Color _card = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: _bg,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Instruksi',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Kartu besar berisi gambar + teks
                    Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Gambar KTP (pakai asset kamu sendiri)
                          SizedBox(
                            width: double.infinity,
                            height: 220,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(4),
                              ),
                              child: Image.asset(
                                'assets/images/ktp.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                            child: Text(
                              'Foto Bagian Depan KTP',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
                            child: _InstruksiList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstruksiList extends StatelessWidget {
  const _InstruksiList();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 12.5, color: Colors.black87, height: 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text('1. Foto harus landscape', style: style),
        SizedBox(height: 4),
        Text(
          '2. Pastikan seluruh KTP berada di dalam bingkai foto dan tidak ada bagian yang terpotong.',
          style: style,
        ),
        SizedBox(height: 4),
        Text(
          '3. Foto harus terlihat jelas, tidak buram, atau terdapat pantulan cahaya.',
          style: style,
        ),
        SizedBox(height: 4),
        Text(
          '4. Foto harus asli, bukan fotokopi, dan tidak diedit.',
          style: style,
        ),
      ],
    );
  }
}