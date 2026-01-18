// lib/screens/owner/stokbarang/stok_barang_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/product_model.dart';
import '../../../providers/product_firestore_provider.dart';
import '../../../providers/store_profile_provider.dart';

class StokBarangScreen extends StatefulWidget {
  const StokBarangScreen({super.key});

  @override
  State<StokBarangScreen> createState() => _StokBarangScreenState();
}

class _StokBarangScreenState extends State<StokBarangScreen> {
  int _selectedIndex = 1; // 0 = Habis, 1 = Aktif, 2 = Draft

  //late final Stream<List<ProductModel>> _productStream;

  /*@override
  void initState() {
    super.initState();
    final store = context.read<StoreProfileProvider>();
    final firestore = context.read<ProductFirestoreProvider>();

    _productStream = firestore.getProductsByStore(store.id);
  }*/

  Widget _bottomNav() {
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
              GestureDetector(
                onTap: () => setState(() => _selectedIndex = 0),
                child: _chip("Habis", _selectedIndex == 0),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedIndex = 1),
                child: _chip("Aktif", _selectedIndex == 1),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedIndex = 2),
                child: _chip("Draft", _selectedIndex == 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? Colors.green : Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _listEmpty() {
    return const Center(
      child: Text("Belum ada produk", style: TextStyle(color: Colors.black54)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProfileProvider>();
    final firestore = context.read<ProductFirestoreProvider>();
    //final productProvider = context.read<ProductFirestoreProvider>();

    if (store.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFF6F4FC),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Stok Barang",
            style: TextStyle(color: Colors.black87),
          ),
        ),
        body: const Center(child: Text("Profil toko belum disimpan.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F4FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Stok Barang",
          style: TextStyle(color: Colors.black87),
        ),
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: firestore.getProductsByStore(store.id),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.hasData || snap.data!.isEmpty) {
            return _listEmpty();
          }

          final products = snap.data!;

          // hitung total stock per produk
          List<ProductModel> aktif = [];
          List<ProductModel> habis = [];
          List<ProductModel> draft = [];

          for (final p in products) {
            if (p.draft == true) {
              draft.add(p);
            } else if (p.stock > 0) {
              aktif.add(p);
            } else {
              habis.add(p);
            }
            /*int totalStock = 0;
            for (final c in p.combinations) {
              // safe: c.stock mungkin nullable -> gunakan default 0
              totalStock += (c.stock ?? 0);
            }

            if (totalStock > 0) {
              aktif.add(p);
            } else {
              habis.add(p);
            }*/
          }

          List<ProductModel> shown;
          if (_selectedIndex == 0) {
            shown = habis;
          } else if (_selectedIndex == 1) {
            shown = aktif;
          } else {
            shown = draft;
          }

          return Column(
            children: [
              const SizedBox(height: 12),
              Expanded(
                child: shown.isEmpty
                    ? _listEmpty()
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        itemCount: shown.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final p = shown[i];
                          final total = p.stock;

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12.withOpacity(0.06),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child:
                                      p.images.isNotEmpty &&
                                          p.images.first.isNotEmpty
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.network(
                                            p.images.first,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.shop,
                                          size: 30,
                                          color: Colors.black45,
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        p.subName,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    const Text(
                                      "Stok",
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "$total",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              _bottomNav(),
            ],
          );
        },
      ),
    );
  }
}
