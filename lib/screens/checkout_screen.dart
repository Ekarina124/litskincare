// lib/screens/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Cart services (gabungan banyak kategori)
// WAJIB ada:
import '../services/cart_service.dart';            // global/sunscreen

// OPSIONAL – aktifkan kalau kamu memang punya servisnya:
//import '../services/cart_toner_service.dart';      // toner
// import '../services/cart_masker_service.dart';
// import '../services/cart_cleaning_service.dart';
// import '../services/cart_pelembab_service.dart';

// Address picker
import 'address_picker_screen.dart';               // AddressPickerScreen + class Address

/// ================== LINE ITEM GABUNGAN (TOP LEVEL) ==================
class _LineItem {
  final String brand;
  final String name;
  final String? imageUrl;
  final int price; // rupiah
  int qty;

  _LineItem({
    required this.brand,
    required this.name,
    required this.price,
    this.imageUrl,
    this.qty = 1,
  });

  String get key => '$brand|$name|${imageUrl ?? ""}';
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // ===== Alamat terpilih (default) =====
  String _nama = 'User';
  String _telp = '(+62) 123 456 7890';
  String _alamat = 'Alamat jl.n kebabdia\nbla bla bla';

  // ===== Pesan & Pembayaran =====
  String? _pesanPenjual;

  // E-wallet vs Bank (exclusive)
  String _metodePembayaran = 'DANA'; // SHOPEEPAY | GOPAY | DANA | BANK
  final List<String> _banks = ['BCA', 'BNI', 'BRI', 'Mandiri', 'CIMB'];
  String? _selectedBank;

  // Nomor VA (contoh). Ganti sesuai VA toko-mu.
  final Map<String, String> _vaByBank = const {
    'BCA': '3901 1234 5678',
    'BNI': '880 1234 5678',
    'BRI': '88099 1234 5678',
    'Mandiri': '895 1234 5678 901',
    'CIMB': '8059 1234 5678',
  };

  // ===== Biaya (atur sesuai kebijakan toko) =====
  static const int _ongkirReguler = 12000;
  static const int _biayaLayanan = 2000;
  static const int _diskonPengiriman = 0;
  static const int _gratisOngkirMin = 150000;

  // ===== Helpers umum =====
  String _rp(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final k = s.length - i;
      b.write(s[i]);
      if (k > 1 && k % 3 == 1) b.write('.');
    }
    return 'Rp $b';
  }

  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nomor VA disalin')),
    );
  }

  void _setMetodeEwallet(String m) {
    setState(() {
      _metodePembayaran = m; // SHOPEEPAY / GOPAY / DANA
      _selectedBank = null;  // pastikan BANK nonaktif (exclusive)
    });
  }

  void _setBank(String? bank) {
    setState(() {
      _selectedBank = bank;
      if (bank != null) _metodePembayaran = 'BANK';
    });
  }

  // ===== Kumpulkan semua item dari tiap cart dan gabungkan =====
  List<_LineItem> _collectAll() {
    final map = <String, _LineItem>{};

    void addLine(String brand, String name, int price, String? imageUrl, int qty) {
      final k = '$brand|$name|${imageUrl ?? ""}';
      if (map.containsKey(k)) {
        map[k]!.qty += qty;
      } else {
        map[k] = _LineItem(brand: brand, name: name, price: price, imageUrl: imageUrl, qty: qty);
      }
    }

    // 1) global/sunscreen cart
    for (final it in CartService.instance.items) {
      addLine(it.brand, it.name, it.price, it.imageUrl, it.qty);
    }

    /* 2) toner cart (aktifkan jika dipakai)
    for (final it in TonerCartService.instance.items) {
      addLine(it.brand, it.name, it.price, it.imageUrl, it.qty);
    }*/

    // 3) kategori opsional — aktifkan jika ada servicenya
    /*
    for (final it in MaskerCartService.instance.items) {
      addLine(it.brand, it.name, it.price, it.imageUrl, it.qty);
    }
    for (final it in CleaningCartService.instance.items) {
      addLine(it.brand, it.name, it.price, it.imageUrl, it.qty);
    }
    for (final it in PelembabCartService.instance.items) {
      addLine(it.brand, it.name, it.price, it.imageUrl, it.qty);
    }
    */

    return map.values.toList();
  }

  int _subtotal(List<_LineItem> lines) => lines.fold(0, (s, it) => s + (it.price * it.qty));
  int _ongkir(int subtotal) => subtotal >= _gratisOngkirMin ? 0 : _ongkirReguler;
  int _totalBayar(List<_LineItem> lines) {
    final sub = _subtotal(lines);
    return sub + _ongkir(sub) + _biayaLayanan - _diskonPengiriman;
    // kalau ada PPN, tambahkan di sini
  }

  // ===== Address picker =====
  Future<void> _editAlamat() async {
    final selected = await Navigator.push<Address>(
      context,
      MaterialPageRoute(builder: (_) => const AddressPickerScreen()),
    );
    if (selected != null) {
      setState(() {
        _nama = selected.nama;
        _telp = selected.telp;
        _alamat = selected.alamat;
      });
    }
  }

  // ===== Pesan =====
  Future<void> _inputPesan() async {
    final c = TextEditingController(text: _pesanPenjual ?? "");
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Pesan untuk Penjual"),
        content: TextField(
          controller: c,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: "Tulis pesan (opsional)...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text("Simpan")),
        ],
      ),
    );
    if (res != null) setState(() => _pesanPenjual = res.trim().isEmpty ? null : res.trim());
  }

  // ====== UI helpers ======
  Widget _rowPay(String left, String right, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(left, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600))),
          Text(right, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _tileBox({required String title, Widget? trailing, VoidCallback? onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _paymentBox() {
    // pill e-wallet (radio-like)
    Widget pill(String label) {
      final selected = _selectedBank == null && _metodePembayaran == label;
      return InkWell(
        onTap: () => _setMetodeEwallet(label),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFB79AF9) : const Color(0xFFF3F1FE),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : Colors.black,
            ),
          ),
        ),
      );
    }

    // Komponen ringkas untuk baris VA + tombol salin
    Widget vaBox(String bank) {
      final va = _vaByBank[bank] ?? '-';
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE6E0FF)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nomor VA', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    va,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: .4),
                  ),
                  const SizedBox(height: 4),
                  Text('Bank $bank · Atas nama Toko', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _copyToClipboard(va.replaceAll(' ', '')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB79AF9),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              child: const Text('SALIN', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),

          // ====== E-WALLET (eksklusif dengan BANK) ======
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              pill('SHOPEEPAY'),
              pill('GOPAY'),
              pill('DANA'),
            ],
          ),

          const SizedBox(height: 14),

          // ====== BANK TRANSFER (eksklusif dengan E-WALLET) ======
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFF3F1FE), borderRadius: BorderRadius.circular(12)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedBank,
                hint: const Text('Pilih BANK'),
                items: _banks.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: (val) => _setBank(val),
                icon: const Icon(Icons.arrow_drop_down),
              ),
            ),
          ),

          // Tampilkan VA kalau bank dipilih
          if (_selectedBank != null) vaBox(_selectedBank!),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dengarkan semua cart yang aktif
    final listenable = Listenable.merge([
      CartService.instance,
      //TonerCartService.instance,
      // MaskerCartService.instance,
      // CleaningCartService.instance,
      // PelembabCartService.instance,
    ]);

    return Scaffold(
      backgroundColor: const Color(0xFFF2ECFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD7CBFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Check Out', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
      ),
      body: AnimatedBuilder(
        animation: listenable,
        builder: (_, __) {
          final lines = _collectAll();
          if (lines.isEmpty) return const Center(child: Text('Tas masih kosong'));

          final sub = _subtotal(lines);
          final ongkir = _ongkir(sub);
          final layanan = _biayaLayanan;
          final diskon = _diskonPengiriman;
          final total = _totalBayar(lines);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ===== Alamat (tap untuk ubah) =====
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: _editAlamat,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: Colors.black87),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_nama, style: const TextStyle(fontWeight: FontWeight.w900)),
                              Text(_telp),
                              const SizedBox(height: 4),
                              Text(_alamat),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text('Ubah', style: TextStyle(color: Colors.black54)),
                            SizedBox(width: 4),
                            Icon(Icons.chevron_right, color: Colors.black54),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ===== Daftar barang =====
              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    for (final it in lines) ...[
                      ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7DBFF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: it.imageUrl == null
                              ? const Icon(Icons.image, size: 24)
                              : Image.network(it.imageUrl!, fit: BoxFit.contain),
                        ),
                        title: Text(it.brand, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(it.name),
                            Text(_rp(it.price), style: const TextStyle(color: Colors.black45)),
                          ],
                        ),
                        trailing: Text('x${it.qty}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      const Divider(height: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ===== Pesan untuk Penjual =====
              _tileBox(
                title: 'Pesan untuk Penjual',
                trailing: Text(
                  _pesanPenjual == null ? 'Tinggalkan pesan ›' : 'Ubah pesan ›',
                  style: const TextStyle(color: Colors.black54),
                ),
                onTap: _inputPesan,
              ),
              if (_pesanPenjual != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F1FE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_pesanPenjual!, style: const TextStyle(fontStyle: FontStyle.italic)),
                ),
              ],
              const SizedBox(height: 10),

              // ===== Pengiriman =====
              _tileBox(
                title: 'Pengiriman',
                trailing: Text(
                  ongkir == 0 ? 'Reguler (Gratis Ongkir)' : 'Reguler (${_rp(ongkir)})',
                  style: const TextStyle(color: Colors.black87),
                ),
                onTap: () {}, // modal kurir kalau ada
              ),
              const SizedBox(height: 16),

              // ===== Metode Pembayaran (exclusive) =====
              _paymentBox(),
              const SizedBox(height: 16),

              // ===== Rincian Pembayaran =====
              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rincian Pembayaran', style: TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    _rowPay('Subtotal Pesanan', _rp(sub)),
                    _rowPay('Subtotal Pengiriman', _rp(ongkir)),
                    _rowPay('Biaya Layanan', _rp(layanan)),
                    _rowPay('Total Diskon Pengiriman', '- ${_rp(diskon)}'),
                    const Divider(height: 20),
                    _rowPay('Total Pembayaran', _rp(total), bold: true),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ===== Tombol Buat Pesanan =====
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    // Validasi: harus pilih e-wallet ATAU bank
                    if (_selectedBank == null && (_metodePembayaran.isEmpty || _metodePembayaran == 'BANK')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Pilih metode pembayaran dulu')),
                      );
                      return;
                    }

                    final via = _selectedBank == null ? _metodePembayaran : 'BANK ($_selectedBank)';
                    final va = _selectedBank == null ? null : _vaByBank[_selectedBank!];
                    final lines = _collectAll();
                    final total = _totalBayar(lines);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Bayar via $via'
                              '${va != null ? '\nVA: $va' : ''}'
                              '\nTotal: ${_rp(total)}'
                              '${_pesanPenjual != null ? '\nPesan: $_pesanPenjual' : ''}',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB79AF9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('BUAT PESANAN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}