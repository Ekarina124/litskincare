// lib/screens/address_picker_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Address {
  final String nama;
  final String telp;
  final String alamat;
  final bool utama;

  const Address({
    required this.nama,
    required this.telp,
    required this.alamat,
    this.utama = false,
  });

  Address copyWith({String? nama, String? telp, String? alamat, bool? utama}) {
    return Address(
      nama: nama ?? this.nama,
      telp: telp ?? this.telp,
      alamat: alamat ?? this.alamat,
      utama: utama ?? this.utama,
    );
  }

  Map<String, dynamic> toJson() =>
      {'nama': nama, 'telp': telp, 'alamat': alamat, 'utama': utama};

  factory Address.fromJson(Map<String, dynamic> j) => Address(
    nama: j['nama'] as String,
    telp: j['telp'] as String,
    alamat: j['alamat'] as String,
    utama: (j['utama'] as bool?) ?? false,
  );
}

class AddressPickerScreen extends StatefulWidget {
  const AddressPickerScreen({Key? key}) : super(key: key);

  @override
  State<AddressPickerScreen> createState() => _AddressPickerScreenState();
}

class _AddressPickerScreenState extends State<AddressPickerScreen> {
  static const _bg = Color(0xFFF2ECFF);
  static const _lilac = Color(0xFFD7CBFF);
  static const _lilacBold = Color(0xFFB79AF9);
  static const _text = Color(0xFF1F1F1F);

  final _prefsKey = 'addresses_v1';
  final _selKey = 'addresses_selected_v1';

  int selectedIndex = 0;
  List<Address> addresses = [];

  // ---------- persistence ----------
  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_prefsKey);
    final sel = sp.getInt(_selKey) ?? 0;

    if (raw == null) {
      // seed pertama kali
      addresses = [
        const Address(
          nama: "User",
          telp: "(+62) 123 456 7890",
          alamat: "Jl. N Kebabdia No. 22\nBanjarmasin, Kalimantan Selatan",
          utama: true,
        ),
        const Address(
          nama: "Aira",
          telp: "(+62) 858-2020-8653",
          alamat:
          "Kuin Selatan RT 08 No 22, Dekat Soto Rina\nBanjarmasin, Kalimantan Selatan",
        ),
      ];
      selectedIndex = 0;
      await _save(); // simpan seed
    } else {
      final list = (jsonDecode(raw) as List)
          .map((e) => Address.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() {
        addresses = list;
        selectedIndex = sel.clamp(0, (addresses.length - 1).clamp(0, 1 << 30));
      });
    }
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
        _prefsKey, jsonEncode(addresses.map((e) => e.toJson()).toList()));
    await sp.setInt(_selKey, selectedIndex);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ---------- helpers ----------
  void _setOnlyOnePrimary(int idxAsPrimary) {
    addresses = [
      for (int i = 0; i < addresses.length; i++)
        addresses[i].copyWith(utama: i == idxAsPrimary)
    ];
  }

  Future<void> _confirmDelete(int index) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus alamat?'),
        content: const Text('Alamat akan dihapus secara permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _lilacBold),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        addresses.removeAt(index);
        if (addresses.isEmpty) {
          addresses.add(const Address(
            nama: 'Alamat Baru',
            telp: '(+62) 000-0000-0000',
            alamat: 'Isi alamat…',
            utama: true,
          ));
          selectedIndex = 0;
        } else {
          if (selectedIndex >= addresses.length) selectedIndex = addresses.length - 1;
          if (!addresses.any((a) => a.utama)) _setOnlyOnePrimary(selectedIndex);
        }
      });
      await _save();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alamat dihapus')));
    }
  }

  Future<Address?> _openAddressForm({Address? initial}) async {
    final namaC = TextEditingController(text: initial?.nama ?? '');
    final telpC = TextEditingController(text: initial?.telp ?? '');
    final alamatC = TextEditingController(text: initial?.alamat ?? '');
    bool utama = initial?.utama ?? false;

    return showModalBottomSheet<Address>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (ctx, ctrl) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: EdgeInsets.only(
            left: 16, right: 16, top: 12, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: ListView(
            controller: ctrl,
            children: [
              Center(
                child: Container(
                  width: 44, height: 5, margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(3)),
                ),
              ),
              Text(initial == null ? 'Tambah Alamat' : 'Ubah Alamat',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              TextField(controller: namaC, decoration: _input('Nama penerima'), textInputAction: TextInputAction.next),
              const SizedBox(height: 12),
              TextField(controller: telpC, decoration: _input('No. Telepon'), keyboardType: TextInputType.phone, textInputAction: TextInputAction.next),
              const SizedBox(height: 12),
              TextField(controller: alamatC, decoration: _input('Alamat lengkap'), minLines: 3, maxLines: 5),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(value: utama, activeColor: _lilacBold, onChanged: (v) { utama = v ?? false; (ctx as Element).markNeedsBuild(); }),
                  const Text('Jadikan sebagai alamat utama', style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    if (namaC.text.trim().isEmpty || telpC.text.trim().isEmpty || alamatC.text.trim().isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Lengkapi semua kolom.')));
                      return;
                    }
                    Navigator.pop(ctx, Address(
                      nama: namaC.text.trim(),
                      telp: telpC.text.trim(),
                      alamat: alamatC.text.trim(),
                      utama: utama,
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _lilacBold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _lilac,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: _text), onPressed: () => Navigator.pop(context)),
        title: const Text("Pilih Alamat", style: TextStyle(fontWeight: FontWeight.w900, color: _text)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("Alamat", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),

          ...List.generate(addresses.length, (index) {
            final a = addresses[index];
            final selected = selectedIndex == index;

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: selected ? _lilacBold : Colors.transparent, width: 2),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  setState(() => selectedIndex = index);
                  await _save();
                  if (!mounted) return;
                  Navigator.pop(context, a);
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // radio
                      Container(
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: selected ? _lilacBold : Colors.grey, width: 2),
                        ),
                        child: Center(
                          child: Container(
                            width: 12, height: 12,
                            decoration: BoxDecoration(color: selected ? _lilacBold : Colors.transparent, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(a.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 6),
                                Text(a.telp, style: const TextStyle(color: Colors.black54)),
                                const Spacer(),
                                TextButton(
                                  onPressed: () async {
                                    final edited = await _openAddressForm(initial: a);
                                    if (edited == null) return;
                                    setState(() {
                                      if (edited.utama) _setOnlyOnePrimary(index);
                                      addresses[index] = edited;
                                      if (edited.utama) selectedIndex = index;
                                    });
                                    await _save();
                                  },
                                  child: const Text('Ubah', style: TextStyle(color: _lilacBold, fontWeight: FontWeight.bold)),
                                ),
                                IconButton(
                                  tooltip: 'Hapus alamat',
                                  onPressed: () => _confirmDelete(index),
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(a.alamat, style: const TextStyle(height: 1.3)),
                            if (a.utama)
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: _lilacBold.withOpacity(.18), borderRadius: BorderRadius.circular(8)),
                                child: const Text("Utama", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _lilacBold)),
                              ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 6),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: () async {
                final created = await _openAddressForm();
                if (created == null) return;
                setState(() {
                  addresses.add(created);
                  if (created.utama) {
                    _setOnlyOnePrimary(addresses.length - 1);
                    selectedIndex = addresses.length - 1;
                  }
                });
                await _save();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alamat ditambahkan')));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _lilacBold,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text("+ Tambah Alamat Baru",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }

  static InputDecoration _input(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: const Color(0xFFF3F1FE),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
  );
}