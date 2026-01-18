// lib/screens/owner/keuangan/keuangan_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/store_profile_provider.dart';

class KeuanganScreen extends StatefulWidget {
  const KeuanganScreen({super.key});

  @override
  State<KeuanganScreen> createState() => _KeuanganScreenState();
}

class _KeuanganScreenState extends State<KeuanganScreen> {
  @override
  void initState() {
    super.initState();

    if (_transactions.isNotEmpty) {
      _transactions.sort(
        (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime),
      );

      final latest = _transactions.first['date'] as DateTime;
      _selectedYear = latest.year;
      _selectedMonth = latest.month - 1;
    }
  }

  static const Color bg = Color(0xFFF4EDFF);
  static const Color pillActive = Color(0xFF1CA3A8);
  static const Color lilac = Color(0xFFBFA3FF);
  static const double cardRadius = 12.0;

  int _section = 0; // 0 pemasukan,1 pengeluaran,2 saldo
  int _period = 0; // 0 bulanan, 1 tahunan
  int _selectedMonth = DateTime.now().month - 1;
  int _selectedYear = DateTime.now().year;

  final List<Map<String, dynamic>> _transactions = [
    {
      'type': 'in',
      'date': DateTime(2025, 1, 10),
      'amount': 15000.0,
      'note': 'dari Jono',
    },
    {
      'type': 'in',
      'date': DateTime(2025, 1, 15),
      'amount': 15000.0,
      'note': 'dari Udin',
    },
    {
      'type': 'out',
      'date': DateTime(2025, 1, 5),
      'amount': 15000.0,
      'note': 'modal',
    },
  ];

  String formatRupiah(double v) {
    final s = v.toInt().toString();
    final buf = StringBuffer();
    int cnt = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      buf.write(s[i]);
      cnt++;
      if (cnt == 3 && i != 0) {
        buf.write('.');
        cnt = 0;
      }
    }
    return 'Rp ' + buf.toString().split('').reversed.join();
  }

  List<Map<String, dynamic>> get _filteredTransactions {
    final list = _transactions.where((t) {
      final DateTime d = t['date'] as DateTime;
      if (_period == 0) {
        return d.year == _selectedYear && d.month == (_selectedMonth + 1);
      } else {
        return d.year == _selectedYear;
      }
    }).toList();
    list.sort(
      (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime),
    );
    return list;
  }

  double get _totalPemasukan {
    return _filteredTransactions
        .where((t) => t['type'] == 'in')
        .fold(0.0, (sum, t) => sum + (t['amount'] as num).toDouble());
  }

  double get _totalPengeluaran {
    return _filteredTransactions
        .where((t) => t['type'] == 'out')
        .fold(0.0, (sum, t) => sum + (t['amount'] as num).toDouble());
  }

  double get _saldo => _totalPemasukan - _totalPengeluaran;

  void _openAddDialog(BuildContext ctx, String type) {
    final amountC = TextEditingController();
    final noteC = TextEditingController();

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.45,
          minChildSize: 0.25,
          maxChildSize: 0.9,
          builder: (context, ctrl) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: ListView(
                controller: ctrl,
                children: [
                  Text(
                    type == 'in' ? 'Tambah Pemasukan' : 'Tambah Pengeluaran',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal (Rp)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteC,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final raw =
                          double.tryParse(
                            amountC.text
                                .replaceAll('.', '')
                                .replaceAll(',', ''),
                          ) ??
                          0.0;
                      if (raw <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Masukkan nominal valid'),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _transactions.add({
                          'type': type,
                          'date': DateTime.now(),
                          'amount': raw,
                          'note': noteC.text,
                        });
                      });
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Transaksi tersimpan (demo UI)'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Simpan'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _sectionPills() {
    Widget pill(String label, int idx) {
      final active = _section == idx;
      return GestureDetector(
        onTap: () => setState(() => _section = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active ? pillActive : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: active ? pillActive : Colors.black12),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        pill('Pemasukan', 0),
        const SizedBox(width: 10),
        pill('Pengeluaran', 1),
        const SizedBox(width: 10),
        pill('Saldo', 2),
      ],
    );
  }

  Widget _smallToggle(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? pillActive : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? Colors.white : Colors.black87),
        ),
      ),
    );
  }

  String _monthName(int i) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return names[i];
  }

  Widget _financeBox({
    required IconData icon,
    required String label,
    required String amountText,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(cardRadius),
        child: Container(
          height: 120, // card tetap
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(cardRadius),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            children: [
              // ICON NGIKUT RUANG ATAS
              Expanded(
                flex: 3,
                child: Center(
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                ),
              ),

              // JARAK FLEKSIBEL
              const SizedBox(height: 6),

              // TEXT NGIKUT SISA RUANG
              Expanded(
                flex: 2,
                child: Center(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        /*Container(
          height: 120,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(cardRadius),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ICON
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),

              const SizedBox(height: 8),

              // TEXT ATAS
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 4),

              // TEXT BAWAH
              Text(
                amountText,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),*/
      ),
    );
  }

  /*Widget _financeBox({required IconData icon, required String label, required String amountText, required Color color, required VoidCallback onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(cardRadius),
        child: Container(
          height: 110,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(cardRadius), border: Border.all(color: Colors.black12), boxShadow: [BoxShadow(color: Colors.black12.withOpacity(0.03), blurRadius: 6, offset: const Offset(0,3))]),
          child: Row(children: [
            Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 22)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(label, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 6), Text(amountText, style: const TextStyle(fontWeight: FontWeight.w800))])),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ]),
        ),
      ),
    );
  }*/

  Widget _transactionsView() {
    final items = _filteredTransactions;
    if (items.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada transaksi pada periode ini',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final t = items[i];
        final d = t['date'] as DateTime;
        final isIn = t['type'] == 'in';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(cardRadius),
            border: Border.all(color: Colors.black12),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isIn ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isIn
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: isIn ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t['note']?.toString().isNotEmpty == true
                          ? t['note']
                          : (isIn ? 'Pemasukan' : 'Pengeluaran'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${d.day} ${_monthName(d.month - 1)} ${d.year}',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                formatRupiah((t['amount'] as num).toDouble()),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isIn ? Colors.green.shade700 : Colors.red.shade700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _saldoView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Saldo',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          Text(
            formatRupiah(_saldo),
            style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProfileProvider>();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              store.name.isEmpty ? 'Keuangan' : store.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Ringkasan Keuangan',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          children: [
            _sectionPills(),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _smallToggle(
                      'Bulanan',
                      _period == 0,
                      () => setState(() => _period = 0),
                    ),
                    const SizedBox(width: 10),
                    _smallToggle(
                      'Tahunan',
                      _period == 1,
                      () => setState(() => _period = 1),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => setState(() => _selectedYear--),
                      icon: const Icon(Icons.chevron_left, color: Colors.blue),
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      '$_selectedYear',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _selectedYear++),
                      icon: const Icon(Icons.chevron_right, color: Colors.blue),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_period == 0)
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 12,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final selected = _selectedMonth == idx;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedMonth = idx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFFCE1FF)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: Center(
                              child: Text(
                                _monthName(idx),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: selected
                                      ? Colors.black87
                                      : Colors.black54,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _financeBox(
                  icon: Icons.arrow_downward_rounded,
                  label: 'Pemasukan',
                  amountText: formatRupiah(_totalPemasukan),
                  color: Colors.green.shade600,
                  onTap: () => setState(() => _section = 0),
                ),
                const SizedBox(width: 10),
                _financeBox(
                  icon: Icons.arrow_upward_rounded,
                  label: 'Pengeluaran',
                  amountText: formatRupiah(_totalPengeluaran),
                  color: Colors.red.shade600,
                  onTap: () => setState(() => _section = 1),
                ),
                const SizedBox(width: 10),
                _financeBox(
                  icon: Icons.account_balance_wallet,
                  label: 'Saldo',
                  amountText: formatRupiah(_saldo),
                  color: pillActive,
                  onTap: () => setState(() => _section = 2),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(child: _section == 2 ? _saldoView() : _transactionsView()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: lilac,
        onPressed: () {
          if (_section == 0)
            _openAddDialog(context, 'in');
          else if (_section == 1)
            _openAddDialog(context, 'out');
          else
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Saldo'),
                content: Text(formatRupiah(_saldo)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      resizeToAvoidBottomInset: true,
      /*bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              Icon(Icons.remove_red_eye_outlined, color: Colors.black54),
              Icon(Icons.wallet_travel_outlined, color: Colors.black54),
              SizedBox(width: 48),
              Icon(Icons.show_chart, color: Colors.black54),
              Icon(Icons.shopping_cart_outlined, color: Colors.black54),
            ],
          ),
        ),
      ),*/
    );
  }
}
