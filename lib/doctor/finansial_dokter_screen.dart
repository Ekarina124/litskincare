import 'package:flutter/material.dart';

class FinansialDokterScreen extends StatefulWidget {
  const FinansialDokterScreen({super.key});

  @override
  State<FinansialDokterScreen> createState() => _FinansialDokterScreenState();
}

class _FinansialDokterScreenState extends State<FinansialDokterScreen> {
  String metode = "Dana";  
  String bankDipilih = "Pilih BANK";

  final List<String> bankList = [
    "BANK MANDIRI",
    "BANK BNI",
    "BANK BRI",
    "BANK BCA",
    "BANK DANAMON",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2ECF8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Finansial",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Text(
              "Simpan",
              style: TextStyle(
                color: Colors.green,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Rekening Pencairan Dana",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),

          // ==================== METODE PEMBAYARAN =========================
          Row(
            children: [
              _metodeItem("SHOPEEPAY", metode == "ShopeePay",
                  () => setState(() => metode = "ShopeePay")),
              const SizedBox(width: 12),
              _metodeItem("GOPAY", metode == "GoPay",
                  () => setState(() => metode = "GoPay")),
              const SizedBox(width: 12),
              _metodeItem("DANA", metode == "Dana",
                  () => setState(() => metode = "Dana")),
            ],
          ),

          const SizedBox(height: 20),

          // ==================== PILIH BANK ============================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 5),
              ],
            ),
            child: DropdownButton<String>(
              value: bankDipilih,
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.keyboard_arrow_down),
              items: [
                const DropdownMenuItem(
                    value: "Pilih BANK", child: Text("Pilih BANK")),
                ...bankList.map((e) =>
                    DropdownMenuItem(value: e, child: Text(e))).toList(),
              ],
              onChanged: (value) => setState(() => bankDipilih = value!),
            ),
          ),

          const SizedBox(height: 20),

          // ==================== NOMOR REKENING ========================
          const Text("No. Rek.", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 5),
              ],
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: "masukkan nomor rekening",
                border: InputBorder.none,
              ),
            ),
          ),

          const SizedBox(height: 30),

          // ==================== BUTTON PENGHASILAN =====================
          GestureDetector(
            onTap: _showPenghasilanBottomSheet,
            child: Row(
              children: const [
                Text("Riwayat Penghasilan",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_ios, size: 16)
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // 🔵 WIDGET: METODE ITEM
  // ===================================================================
  Widget _metodeItem(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.blue.shade100 : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(text, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  // ===================================================================
  // 🔵 POPUP BOTTOM SHEET → Dua Tab
  // ===================================================================
  void _showPenghasilanBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return DefaultTabController(
          length: 2,
          child: SizedBox(
            height: 450,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10)),
                ),

                const SizedBox(height: 20),

                const TabBar(
                  indicatorColor: Colors.black,
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.black45,
                  tabs: [
                    Tab(text: "Penghasilan"),
                    Tab(text: "Status Dana"),
                  ],
                ),

                Expanded(
                  child: TabBarView(
                    children: [
                      _tabPenghasilan(),
                      _tabStatusDana(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===================================================================
  // 🔵 TAB 1 — PENGHASILAN
  // ===================================================================
  Widget _tabPenghasilan() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text("November 2025",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),

        _incomeItem("Pemasukan", "3 Nov 2025 | 18:00", "Rp 15.000", "dari Lee Jeno"),
        _incomeItem("Pemasukan", "3 Nov 2025 | 19:30", "Rp 15.000", "dari Udin"),
        _incomeItem("Pemasukan", "4 Nov 2025 | 20:00", "Rp 15.000", "dari Tepuk"),
      ],
    );
  }

  Widget _incomeItem(String title, String time, String amount, String from) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(time),
                  Text(from, style: const TextStyle(color: Colors.black45)),
                ]),
          ),
          Text(amount,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ===================================================================
  // 🔵 TAB 2 — STATUS DANA
  // ===================================================================
  Widget _tabStatusDana() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text("Dana yang sudah dicairkan",
            style: TextStyle(fontWeight: FontWeight.bold)),

        const SizedBox(height: 12),

        _statusItem("3 Nov 2025 | 22:00", "Rp 1.500.000"),
        _statusItem("4 Des 2025 | 09:00", "Rp 1.000.000"),
        _statusItem("1 Feb 2026 | 13:00", "Rp 2.200.000"),
      ],
    );
  }

  Widget _statusItem(String time, String amount) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: Text(time)),
          Text(amount,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
