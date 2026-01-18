// lib/screens/owner/kunjungi_toko_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/product_model.dart';
import '../../../providers/product_firestore_provider.dart';
//import '../../../providers/store_profile_provider.dart';
import '../../toko/toko_product_detail.dart'; // <-- path diperbaiki ke screens/toko/
import 'package:cloud_firestore/cloud_firestore.dart';

class KunjungiTokoScreen extends StatefulWidget {
  final String storeId;

  const KunjungiTokoScreen({super.key, required this.storeId});

  @override
  State<KunjungiTokoScreen> createState() => _KunjungiTokoScreenState();
}

class _KunjungiTokoScreenState extends State<KunjungiTokoScreen> {
  static const Color bg = Color(0xFFF4EDFF);
  static const Color textColor = Color(0xFF1F1F1F);
  bool _tabProduk = true;

  // kategori yang dipilih saat di tab Kategori (null = belum pilih)
  String? _selectedCategory;

  Widget _productImagePlaceholder() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 130,
        color: const Color(0xFFF0E6FF),
        child: const Center(
          child: Icon(Icons.image, size: 40, color: Colors.black38),
        ),
      ),
    );
  }

  // ---------- Kartu produk yang tappable ----------
  Widget _productCard(ProductModel p) {
    double? minPrice;
    try {
      if (p.combinations.isNotEmpty) {
        for (final c in p.combinations) {
          final double price = (c.price ?? 0).toDouble();
          if (minPrice == null || price < minPrice) minPrice = price;
        }
      }
    } catch (_) {
      minPrice = null;
    }

    int totalStock = 0;
    try {
      for (final c in p.combinations) {
        totalStock += (c.stock ?? 0);
      }
    } catch (_) {
      totalStock = 0;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        clipBehavior: Clip.hardEdge,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TokoProductDetail(productId: p.id),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.images.isNotEmpty && (p.images.first).isNotEmpty)
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: Image.network(
                    p.images.first,
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _productImagePlaceholder(),
                    loadingBuilder: (ctx, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        height: 130,
                        color: const Color(0xFFF0E6FF),
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                  ),
                )
              else
                _productImagePlaceholder(),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                child: Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "Stok $totalStock",
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      minPrice != null
                          ? "Rp ${minPrice.toStringAsFixed(0)}"
                          : "-",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.more_vert,
                      size: 16,
                      color: Colors.black45,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // --------------------------------------------------

  /*Widget _bottomNav() {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black12, offset: Offset(0, -2))]),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.chat_bubble_outline, size: 24, color: Colors.black54),
              Icon(Icons.account_balance_wallet_outlined, size: 24, color: Colors.black54),
              Icon(Icons.show_chart, size: 24, color: Colors.black54),
              Icon(Icons.receipt_long_outlined, size: 24, color: Colors.black54),
              Icon(Icons.shopping_cart_outlined, size: 24, color: Colors.black54),
            ],
          ),
        ),
      ),
    );
  }*/

  // helper: build kategori chips bar
  Widget _buildCategoryChips(List<String> cats) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          const SizedBox(width: 4),
          for (final c in cats)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ChoiceChip(
                label: Text(
                  c,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                selected: _selectedCategory == c,
                onSelected: (_) => setState(() {
                  _selectedCategory = (_selectedCategory == c) ? null : c;
                }),
                selectedColor: const Color(0xFFD6B4F3),
                backgroundColor: Colors.white,
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //final store = context.watch<StoreProfileProvider>();
    final productProvider = context.read<ProductFirestoreProvider>();

    //final bool hasStoreId = (store.id).isNotEmpty;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Kunjungi Toko",
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('store_profiles')
                  .doc(widget.storeId)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(height: 60);
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Text("Toko tidak ditemukan");
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;

                final photoUrl = data['photoUrl'] ?? '';
                final name = data['name'] ?? 'Nama Toko';
                final email = data['email'] ?? '';

                return Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white,
                      backgroundImage: photoUrl.isNotEmpty
                          ? NetworkImage(photoUrl)
                          : null,
                      child: photoUrl.isEmpty
                          ? const Icon(Icons.store, color: Colors.black54)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => setState(() {
                    _tabProduk = true;
                    _selectedCategory = null;
                  }),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    decoration: BoxDecoration(
                      color: _tabProduk ? Colors.black : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Center(
                      child: Text(
                        "Produk",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _tabProduk ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => setState(() {
                    _tabProduk = false;
                    _selectedCategory = null;
                  }),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    decoration: BoxDecoration(
                      color: !_tabProduk ? Colors.black : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Center(
                      child: Text(
                        "Kategori",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: !_tabProduk ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Expanded(
              child: _tabProduk
                  ? StreamBuilder<List<ProductModel>>(
                      stream: productProvider.getProductsByStore(
                        widget.storeId,
                      ),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (snap.hasError) {
                          return Center(child: Text('Error: ${snap.error}'));
                        }

                        final products = snap.data ?? [];
                        if (products.isEmpty) {
                          return const Center(
                            child: Text(
                              "Belum ada produk.",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          );
                        }

                        return GridView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 3 / 4.4,
                              ),
                          itemCount: products.length,
                          itemBuilder: (context, index) =>
                              _productCard(products[index]),
                        );
                      },
                    )
                  : StreamBuilder<List<ProductModel>>(
                      stream: productProvider.getProductsByStore(
                        widget.storeId,
                      ),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (snap.hasError) {
                          return Center(child: Text('Error: ${snap.error}'));
                        }

                        final products = snap.data ?? [];
                        final cats = <String>{};

                        for (final p in products) {
                          final cat = p.category.toString().trim();
                          if (cat.isNotEmpty) cats.add(cat);
                        }

                        final categories = cats.toList()..sort();

                        if (categories.isEmpty) {
                          return const Center(
                            child: Text(
                              "Belum ada kategori.",
                              style: TextStyle(color: Colors.black54),
                            ),
                          );
                        }

                        if (_selectedCategory == null) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.all(8),
                                child: Text(
                                  'Pilih kategori',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              _buildCategoryChips(categories),
                            ],
                          );
                        }

                        final filtered = products
                            .where(
                              (p) =>
                                  p.category.toLowerCase() ==
                                  _selectedCategory!.toLowerCase(),
                            )
                            .toList();

                        return GridView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 3 / 4.4,
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) =>
                              _productCard(filtered[index]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      //bottomNavigationBar: _bottomNav(),
    );
  }
}
