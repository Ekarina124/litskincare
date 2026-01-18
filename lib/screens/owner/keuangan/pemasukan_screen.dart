// lib/screens/owner/keuangan/pemasukan_screen.dart
import 'package:flutter/material.dart';

class PemasukanScreen extends StatefulWidget {
  const PemasukanScreen({super.key});

  @override
  State<PemasukanScreen> createState() => _PemasukanScreenState();
}

class _PemasukanScreenState extends State<PemasukanScreen> {
  bool _isBulanan = true;
  int _selectedMonth = DateTime.now().month - 1;
  int _selectedYear = DateTime.now().year;

  final List<String> _months = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];

  final List<Map<String, dynamic>> _mock = [
    {'date': '10 Jan 2025', 'title': 'Penjualan A', 'amount': 15000},
    {'date': '15 Jan 2025', 'title': 'Penjualan B', 'amount': 15000},
  ];

  @override
  Widget build(BuildContext context) {
    final list = _mock; // ganti dgn Firestore stream nanti
    return Container(
      color: const Color(0xFFF4EDFF),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              _smallToggle('Bulanan', _isBulanan, () => setState(() => _isBulanan = true)),
              const SizedBox(width: 12),
              _smallToggle('Tahunan', !_isBulanan, () => setState(() => _isBulanan = false)),
              const Spacer(),
              Row(children: [IconButton(onPressed: () => setState(() => _selectedYear--), icon: const Icon(Icons.chevron_left)), Text('$_selectedYear', style: const TextStyle(fontWeight: FontWeight.w700)), IconButton(onPressed: () => setState(() => _selectedYear++), icon: const Icon(Icons.chevron_right))])
            ]),
          ),
          if (_isBulanan)
            SizedBox(height: 40, child: ListView.separated(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), itemBuilder: (_, i) {
              final sel = i == _selectedMonth;
              return GestureDetector(onTap: () => setState(() => _selectedMonth = i), child: Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: sel ? Colors.green.shade600 : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.black12)), child: Text(_months[i], style: TextStyle(color: sel ? Colors.white : Colors.black87))));
            }, separatorBuilder: (_, __) => const SizedBox(width: 8), itemCount: _months.length)),
          const SizedBox(height: 12),
          Expanded(child: list.isEmpty ? const Center(child: Text('Belum ada pemasukan', style: TextStyle(color: Colors.black54))) : ListView.separated(padding: const EdgeInsets.all(12), itemBuilder: (c,i){
            final it = list[i];
            return ListTile(leading: CircleAvatar(child: Text(it['title'][0])), title: Text(it['title']), subtitle: Text(it['date']), trailing: Text('Rp ${it['amount']}', style: const TextStyle(fontWeight: FontWeight.w700)));
          }, separatorBuilder: (_,__)=>const SizedBox(height:10), itemCount: list.length)),
        ],
      ),
    );
  }

  Widget _smallToggle(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: selected ? Colors.green.shade600 : Colors.white, borderRadius: BorderRadius.circular(999), border: Border.all(color: Colors.black12)), child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.black87))));
  }
}