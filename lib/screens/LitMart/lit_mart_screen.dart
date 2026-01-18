// lib/screens/LitMart/lit_mart_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:lit_skincare/providers/admin_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:lit_skincare/providers/product_firestore_provider.dart';
import 'package:lit_skincare/models/product_model.dart';
import 'package:lit_skincare/screens/toko/toko_product_detail.dart';

/// ================== WARNA GLOBAL ==================
const _kBg = Color(0xFFF2ECFF);
const _kHeader = Color(0xFFD7CBFF);
const _kText = Color(0xFF1F1F1F);
const _kSearchBg = Color(0xFFEAE2FF);
const _kFilterBg = Color(0xFFD7CBFF);

num _normalizePrice(num v) {
  // kalau ada harga kepeleset kayak 6600 atau 8500000
  if (v > 0 && v < 1000) {
    return v * 1000; // 66 -> 66.000
  }
  if (v > 10000000) {
    return (v / 100).round(); // 8.500.000 -> 85.000
  }
  return v;
}


String priceRangeFromCombinations(
  ProductModel p,
  String Function(num) rp,
) {
  if (p.combinations.isNotEmpty) {
    final prices = p.combinations
        .map((c) => _normalizePrice(c.price ?? 0))
        .where((v) => v > 0)
        .toList();

    if (prices.isEmpty) return rp(0);

    prices.sort();
    final min = prices.first;
    final max = prices.last;

    if (min == max) {
      return rp(min);
    }
    return '${rp(min)} - ${rp(max)}';
  }

  return rp(_normalizePrice(p.price));
}


class LitMartScreen1 extends StatelessWidget {
  const LitMartScreen1({super.key});

  String _rp(num v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final k = s.length - i;
      b.write(s[i]);
      if (k > 1 && k % 3 == 1) b.write('.');
    }
    return 'Rp $b';
  }

  @override
  Widget build(BuildContext context) {
    final firestoreProv = context.read<ProductFirestoreProvider>();
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isAdmin = context.watch<AdminProvider>().isAdmin;

    return Scaffold(
      backgroundColor: _kBg,

      // ================== HEADER ATAS ==================
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: Container(
          color: _kHeader,
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                if (Navigator.canPop(context))
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: _kText),
                    onPressed: () => Navigator.pop(context),
                  ),
                const Spacer(),
                const Icon(Icons.public, size: 20, color: _kText),
                const SizedBox(width: 4),
                const Text(
                  'ID',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _kText,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline, color: _kText),
                  onPressed: () =>
                      Navigator.pushNamed(context, '/chat-litmart'),
                ),
                const SizedBox(width: 2),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/cart',
                    ), // pastikan route '/cart' ada
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 18,
                            color: _kText,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Tas',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _kText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // ================== BODY ==================
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Lit-Mart',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: _kText,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // SEARCH + FILTER BAR (UI only)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 44,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: const TextStyle(
                    color: Colors.black38,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: Colors.black45,
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _openFilter(context),
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: _kHeader,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.tune, size: 20, color: _kText),
                      ),
                    ),
                  ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  filled: true,
                  fillColor: _kSearchBg,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ================== GRID PRODUK DARI PROVIDER ==================
          Expanded(
            child: StreamBuilder<List<ProductModel>>(
              stream: firestoreProv.getAllProducts(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Terjadi kesalahan: ${snapshot.error}'),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final products = snapshot.data ?? [];

                // tampilkan hanya produk non-draft untuk user biasa
                final visibleProducts = products
                    .where((p) => p.draft != true)
                    .toList();

                if (visibleProducts.isEmpty) {
                  final items = List.generate(
                    4,
                    (_) => const _MartItem.placeholder(),
                  );

                  return GridView.builder(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      16 + bottomInset + 64,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: .62,
                        ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return const _PlaceholderCard();
                      // atau nanti bisa: _ProductCard(item: items[index], ...)
                    },
                  );
                }

                // map ProductModel -> _MartItem (lokal), sekarang menyertakan productId
                final items = visibleProducts.map((p) {
                  final imageUrlCandidate = (p.images.isNotEmpty)
                      ? p.images.first
                      : null;
                  final prices = p.combinations.isNotEmpty
                      ? p.combinations
                            .map((c) => c.price ?? 0)
                            .where((v) => v > 0)
                            .toList()
                      : <num>[p.price];

                  prices.sort();

                  return _MartItem(
                    id: p.id,
                    brand: p.subName.isNotEmpty ? p.subName : '',
                    name: p.name,

                    // badge kiri → harga TERKECIL
                    price: prices.first.toInt(),

                    imageUrl: imageUrlCandidate,

                    // teks kanan → RENTANG HARGA
                    noteRight: priceRangeFromCombinations(p, _rp),

                    isPlaceholder: false,
                    category: p.category,
                  );
                }).toList();

                return GridView.builder(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    16 + bottomInset + 64,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: .62,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    if (item.isPlaceholder) return const _PlaceholderCard();
                    return _ProductCard(
                      item: item,
                      priceText: _rp(item.price ?? 0),
                      isAdmin: isAdmin,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // bottom nav: gunakan MainBottomNav dengan active = mart
      //bottomNavigationBar: const MainBottomNav(active: MainTab.mart),
    );
  }

  void _openFilter(BuildContext context) {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(.55),
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.45,
          minChildSize: 0.35,
          maxChildSize: 0.7,
          builder: (ctx, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: _kBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // drag handle
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Perawatan Kulit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: _kText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _filterChip(sheetCtx, 'Sunscreen', 'Sunscreen'),
                        _filterChip(sheetCtx, 'Toner', 'Toner'),
                        _filterChip(sheetCtx, 'Masker', 'Masker'),
                        _filterChip(sheetCtx, 'Cleaning', 'Cleaning'),
                        _filterChip(sheetCtx, 'Pelembab', 'Pelembab'),
                      ],
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Kosmetik',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: _kText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _filterChip(sheetCtx, 'Wajah', 'Wajah'),
                        _filterChip(sheetCtx, 'Mata', 'Mata'),
                        _filterChip(sheetCtx, 'Lip', 'Lip'),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Widget _filterChip(BuildContext ctx, String label, String category) {
    return InkWell(
      onTap: () {
        Navigator.pop(ctx); // tutup sheet dulu
        // buka layar kategori yang hanya menampilkan produk dengan category yang dipilih
        Navigator.push(
          ctx,
          MaterialPageRoute(
            builder: (_) => CategoryMartScreen(category: category),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: _kFilterBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: _kText,
          ),
        ),
      ),
    );
  }
}

/// ================== MODEL ITEM ==================
class _MartItem {
  final String? id; // <-- product id (dipakai untuk navigasi)
  final String? brand;
  final String? name;
  final int? price;
  final String? imageUrl;
  final String? noteRight;
  final bool isPlaceholder;
  final String? category;

  const _MartItem({
    this.id,
    required this.brand,
    required this.name,
    required this.price,
    this.imageUrl,
    this.noteRight,
    required this.isPlaceholder,
    this.category,
  });

  const _MartItem.placeholder()
    : id = null,
      brand = null,
      name = null,
      price = null,
      imageUrl = null,
      noteRight = null,
      isPlaceholder = true,
      category = null;
}

/// ================== KARTU PRODUK ==================
class _ProductCard extends StatelessWidget {
  final _MartItem item;
  final String priceText;
  final bool isAdmin;
  const _ProductCard({
    required this.item,
    required this.priceText,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Material(
          color: Colors.white,
          elevation: 2,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () {
              // navigasi ke detail produk (pakai product id)
              if (item.id != null && item.id!.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TokoProductDetail(productId: item.id!),
                  ),
                );
              } else {
                // fallback: tampil toast
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Product id tidak tersedia')),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 130,
                      width: double.infinity,
                      color: const Color(0xFFE7DBFF),
                      alignment: Alignment.center,
                      child: (item.imageUrl == null || item.imageUrl!.isEmpty)
                          ? const Icon(
                              Icons.image_not_supported_outlined,
                              size: 40,
                              color: Colors.black26,
                            )
                          : Image.network(
                              item.imageUrl!,
                              fit: BoxFit.contain,
                              errorBuilder: (ctx, err, st) => const Icon(
                                Icons.broken_image,
                                size: 36,
                                color: Colors.black26,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.brand ?? '',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    item.name ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _kText,
                      height: 1.20,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F3FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          priceText,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: _kText,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          item.noteRight ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Colors.black45,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isAdmin && item.id != null)
          Positioned(
            top: 6,
            right: 6,
            child: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (dialogCtx) {
                    return AlertDialog(
                      title: const Text(
                        'Hapus Produk?',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      content: const Text(
                        'Produk yang dihapus tidak bisa dikembalikan. '
                        'Yakin ingin melanjutkan?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogCtx); // tutup dialog
                          },
                          child: const Text('Batal'),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            Navigator.pop(dialogCtx); // tutup dialog dulu

                            await FirebaseFirestore.instance
                                .collection('products')
                                .doc(item.id)
                                .delete();

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Produk berhasil dihapus'),
                              ),
                            );
                          },
                          child: const Text('Hapus'),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}

/// ================== KARTU PLACEHOLDER ==================
class _PlaceholderCard extends StatelessWidget {
  const _PlaceholderCard();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(color: const Color(0xFFE7DBFF)),
        ),
      ),
    );
  }
}

/// ================== BOTTOM NAV (MainBottomNav) ==================
/*enum MainTab { home, learn, chat, mart }

class MainBottomNav extends StatelessWidget {
  final MainTab active;
  const MainBottomNav({required this.active, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF6F4FC);
    const purple = Color(0xFF6B36B8);
    const iconColor = Colors.black87;

    Widget _navItem({
      required IconData icon,
      required String routeName,
      required bool isActive,
      required VoidCallback onPressed,
    }) {
      // special highlight style for Chat to match the reference image
      if (isActive && icon == Icons.chat_bubble_outline) {
        return GestureDetector(
          onTap: onPressed,
          child: Container(
            width: 56,
            height: 40,
            decoration: BoxDecoration(
              color: purple,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: Colors.white),
          ),
        );
      }

      // special style for mart when active
      if (isActive && icon == Icons.shopping_bag_outlined) {
        return GestureDetector(
          onTap: onPressed,
          child: Container(
            width: 56,
            height: 40,
            decoration: BoxDecoration(
              color: purple.withOpacity(0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor),
          ),
        );
      }

      return IconButton(
        icon: Icon(icon, color: (isActive ? iconColor : Colors.black54)),
        onPressed: onPressed,
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: const BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Home
            _navItem(
              icon: Icons.home_outlined,
              routeName: '/home',
              isActive: active == MainTab.home,
              onPressed: () {
                if (active != MainTab.home)
                  Navigator.pushNamed(context, '/home');
              },
            ),

            // Learn / Book
            _navItem(
              icon: Icons.menu_book_outlined,
              routeName: '/learn',
              isActive: active == MainTab.learn,
              onPressed: () {
                if (active != MainTab.learn)
                  Navigator.pushNamed(context, '/learn');
              },
            ),

            // Chat
            _navItem(
              icon: Icons.chat_bubble_outline,
              routeName: '/chat',
              isActive: active == MainTab.chat,
              onPressed: () {
                if (active != MainTab.chat)
                  Navigator.pushNamed(context, '/chat');
              },
            ),

            // Mart / Bag
            _navItem(
              icon: Icons.shopping_bag_outlined,
              routeName: '/mart',
              isActive: active == MainTab.mart,
              onPressed: () {
                if (active != MainTab.mart)
                  Navigator.pushNamed(context, '/mart');
              },
            ),
          ],
        ),
      ),
    );
  }
}*/

/// ================== CATEGORY SCREEN ==================
class CategoryMartScreen extends StatelessWidget {
  final String category;

  const CategoryMartScreen({super.key, required this.category});

  String _rp(num v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final k = s.length - i;
      b.write(s[i]);
      if (k > 1 && k % 3 == 1) b.write('.');
    }
    return 'Rp $b';
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AdminProvider>().isAdmin;
    final prov = context.read<ProductFirestoreProvider>();
    final catLower = category.toLowerCase();
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kHeader,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(
          category,
          style: const TextStyle(fontWeight: FontWeight.w700, color: _kText),
        ),
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: prov.getAllProducts(),
        builder: (ctx, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());

          final all = snap.data ?? [];
          final filtered = all
              .where((p) {
                final cat = p.category.toLowerCase();
                return cat == catLower;
              })
              .where((p) => p.draft != true)
              .toList();

          if (filtered.isEmpty) {
            return Center(
              child: Text(
                'Tidak ada produk pada kategori "$category".',
                style: const TextStyle(color: Colors.black54),
              ),
            );
          }

          final items = filtered.map((p) {
            final imageUrlCandidate = (p.images.isNotEmpty)
                ? p.images.first
                : null;
            final prices = p.combinations.isNotEmpty
                ? p.combinations
                      .map((c) => c.price ?? 0)
                      .where((v) => v > 0)
                      .toList()
                : <num>[p.price];

            prices.sort();

            return _MartItem(
              id: p.id,
              brand: p.subName,
              name: p.name,
              price: prices.first.toInt(),
              imageUrl: imageUrlCandidate,
              noteRight: priceRangeFromCombinations(p, _rp),
              isPlaceholder: false,
              category: p.category,
            );
          }).toList();

          return GridView.builder(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset + 64),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: .62,
            ),
            itemCount: items.length,
            itemBuilder: (ctx, i) => _ProductCard(
              item: items[i],
              priceText: _rp(items[i].price ?? 0),
              isAdmin: isAdmin,
            ),
          );
        },
      ),
    );
  }
}
