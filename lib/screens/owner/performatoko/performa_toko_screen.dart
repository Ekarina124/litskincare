// lib/screens/owner/performa_toko_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PerformaTokoScreen extends StatefulWidget {
  const PerformaTokoScreen({super.key});

  @override
  State<PerformaTokoScreen> createState() => _PerformaTokoScreenState();
}

class _PerformaTokoScreenState extends State<PerformaTokoScreen> {
  static const Color bg = Color(0xFFF6F4FC);
  static const Color lilac = Color(0xFFBFA3FF);
  static const Color text = Color(0xFF1F1F1F);

  // ===== TAHUN & BULAN =====
  final List<int> years = [2025, 2026];
  int selectedYearIndex = 0;

  final List<String> months = [
    "Januari",
    "Februari",
    "Maret",
    "April",
    "Mei",
    "Juni",
    "Juli",
    "Agustus",
    "September",
    "Oktober",
    "November",
    "Desember",
  ];
  int selectedMonthIndex = 0; // 0 = Januari

  // ===== DATA GRAFIK DARI FIRESTORE =====
  List<double> _chartData = []; // penghasilan per hari
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadChart(); // pertama kali masuk layar, langsung load data
  }

  // =====================================================
  //      LOAD DATA PENGHASILAN PER HARI DARI FIRESTORE
  // =====================================================
  Future<void> _loadChart() async {
    setState(() {
      _loading = true;
    });

    try {
      final int year = years[selectedYearIndex];
      final int month = selectedMonthIndex + 1; // 0 => Januari => 1

      // range tanggal bulan ini
      final DateTime start = DateTime(year, month, 1);
      final DateTime end = (month == 12)
          ? DateTime(year + 1, 1, 1)
          : DateTime(year, month + 1, 1);

      final int daysInMonth = DateUtils.getDaysInMonth(year, month);
      final List<double> dailyRevenue =
      List<double>.filled(daysInMonth, 0.0); // index 0 = tanggal 1

      // ⬇️ QUERY FIRESTORE
      final snap = await FirebaseFirestore.instance
          .collection('toko_sales') // ganti kalau nama koleksi beda
          .where('storeId',
          isEqualTo:
          'TOKO_1') // TODO: ganti ke storeId asli kalau sudah ada auth
          .where('createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('createdAt', isLessThan: Timestamp.fromDate(end))
          .get();

      for (final doc in snap.docs) {
        final data = doc.data();

        final ts = data['createdAt'] as Timestamp?;
        final num? totalRaw = data['total'] as num?;
        if (ts == null || totalRaw == null) continue;

        final double total = totalRaw.toDouble();
        final int day = ts.toDate().day; // 1..31

        if (day >= 1 && day <= daysInMonth) {
          dailyRevenue[day - 1] += total;
        }
      }

      setState(() {
        _chartData = dailyRevenue;
      });
    } catch (e) {
      // kalau error, tampilkan snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal memuat data performa: $e"),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: text),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Performa Toko",
          style: TextStyle(
            color: text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 4),

          // ================== PILIH TAHUN ==================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _yearChip(0),
                const SizedBox(width: 8),
                _yearChip(1),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // ================== TAB BULAN ==================
          SizedBox(
            height: 32,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: months.length,
              itemBuilder: (context, index) {
                final bool selected = index == selectedMonthIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedMonthIndex = index;
                    });
                    _loadChart(); // reload data untuk bulan baru
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 18),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          months[index],
                          style: TextStyle(
                            fontSize: 11,
                            color: selected ? Colors.black : Colors.black54,
                            fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 2,
                          width: 40,
                          color:
                          selected ? Colors.blueAccent : Colors.transparent,
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // ================== GRAFIK ==================
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _chartCard(),
                ],
              ),
            ),
          ),
        ],
      ),

      // ================== BOTTOM NAV ==================
     // bottomNavigationBar: _bottomNav(),
    );
  }

  // ===== CHIP TAHUN =====
  Widget _yearChip(int index) {
    final bool selected = index == selectedYearIndex;
    final int year = years[index];

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedYearIndex = index;
        });
        _loadChart(); // reload data untuk tahun baru
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? lilac : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          year.toString(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  // ===== KARTU GRAFIK =====
  Widget _chartCard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _buildChart(),
      ),
    );
  }

  Widget _buildChart() {
    final data = _chartData;

    if (data.isEmpty) {
      return const Center(
        child: Text(
          "Belum ada data",
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      );
    }

    final double maxVal =
    data.reduce((a, b) => a > b ? a : b); // nilai terbesar (buat scale)
    final double safeMax = maxVal == 0 ? 1 : maxVal;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double chartHeight = constraints.maxHeight - 16;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(data.length, (i) {
            final double value = data[i];
            final double barHeight = (value / safeMax) * chartHeight;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: Colors.cyanAccent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  // ===== BOTTOM NAV =====
  /*Widget _bottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.inventory_2_outlined,
                  size: 24, color: Colors.black54),
              const Icon(Icons.article_outlined,
                  size: 24, color: Colors.black54),
              const Icon(Icons.account_balance_wallet_outlined,
                  size: 24, color: Colors.black54),
              const Icon(Icons.shopping_cart_outlined,
                  size: 24, color: Colors.black54),
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: lilac,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.show_chart,
                    size: 22, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }*/
}