// lib/screens/owner/kunjungitoko/toko_products_grid.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../toko/toko_product_detail.dart'; // sesuaikan path kalau beda

class TokoProductsGrid extends StatelessWidget {
  final String storeId; // id toko (BENAR)

  const TokoProductsGrid({super.key, required this.storeId});


  static const Color bg = Color(0xFFF4EDFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: const Text(
          "Produk Toko",
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("toko_products")
            .where("storeId", isEqualTo: storeId)
            .where("draft", isEqualTo: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada produk",
                style: TextStyle(fontFamily: "Poppins"),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: .70,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, i) {
              final raw = docs[i].data() as Map<String, dynamic>? ?? {};
              final id = docs[i].id;
              final name = (raw["name"] ?? '-')?.toString() ?? '-';

              // parse images safely
              final images = <String>[];
              if (raw["images"] is List) {
                try {
                  images.addAll(List<String>.from(raw["images"]));
                } catch (_) {}
              }

              // parse combinations safely
              final combosRaw = raw["combinations"] is List ? List.from(raw["combinations"]) : <dynamic>[];
              final price = _ambilHargaTerendah(combosRaw);

              return _ProductCard(
                productId: id,
                name: name,
                images: images,
                price: price,
                onTap: () {
                  debugPrint("Tapped product: $id");
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TokoProductDetail(productId: id)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  // ambil harga termurah dari variasi (defensif)
  static double _ambilHargaTerendah(List combos) {
    try {
      final prices = <double>[];
      for (final c in combos) {
        if (c is Map && c.containsKey("price")) {
          final v = c["price"];
          if (v is num) prices.add(v.toDouble());
          else if (v is String) {
            final parsed = double.tryParse(v.replaceAll(',', ''));
            if (parsed != null) prices.add(parsed);
          }
        }
      }
      if (prices.isEmpty) return 0;
      prices.sort();
      return prices.first;
    } catch (_) {
      return 0;
    }
  }
}

class _ProductCard extends StatelessWidget {
  final String productId;
  final String name;
  final List<String> images;
  final double price;
  final VoidCallback onTap;

  const _ProductCard({
    required this.productId,
    required this.name,
    required this.images,
    required this.price,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Padding agar area tidak menempel ke tepi
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        elevation: 2,
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Konten kartu
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // GAMBAR
                Container(
                  height: 120,
                  width: double.infinity,
                  color: const Color(0xFFE8DAFF),
                  child: images.isEmpty
                      ? const Center(child: Icon(Icons.image_not_supported_outlined, size: 36, color: Colors.grey))
                      : Image.network(
                    images.first,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 120,
                    loadingBuilder: (ctx, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)));
                    },
                    errorBuilder: (ctx, err, st) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                  ),
                ),

                const SizedBox(height: 8),

                // NAMA
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w600),
                  ),
                ),

                const Spacer(),

                // HARGA + menu
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          price > 0 ? "Rp ${price.toStringAsFixed(0)}" : "-",
                          style: const TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                      PopupMenuButton<int>(
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 1, child: Text("Edit")),
                          const PopupMenuItem(value: 2, child: Text("Hapus")),
                        ],
                        onSelected: (val) {
                          if (val == 1) Navigator.pushNamed(context, '/owner-products/edit', arguments: productId);
                          if (val == 2) {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Hapus"),
                                content: const Text("Hapus produk ini?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hapus")),
                                ],
                              ),
                            );
                          }
                        },
                      )
                    ],
                  ),
                ),
              ],
            ),

            // Full-area GestureDetector di atas semua konten (paling robust)
            Positioned.fill(
              child: _TapCatcher(
                onTap: () {
                  debugPrint(">>> TAP CAPTURED productId=$productId");
                  onTap();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper widget yang menangkap tap meskipun ada overlay ringan
class _TapCatcher extends StatelessWidget {
  final VoidCallback onTap;
  const _TapCatcher({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        debugPrint("PointerDown detected on card");
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTap,
        child: Container(color: Colors.transparent),
      ),
    );
  }
}