// lib/screens/owner/products/product_list_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:provider/provider.dart';

//import '../../../providers/admin_provider.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  static const Color lilac = Color(0xFFF4EDFF);

  @override
  Widget build(BuildContext context) {
    // ambil admin provider (pastikan AdminProvider sudah didaftarkan di main.dart)
    //final adminProv = Provider.of<AdminProvider>(context);

    return Scaffold(
      backgroundColor: lilac,
      appBar: AppBar(
        backgroundColor: lilac,
        elevation: 0,
        title: const Text(
          "Produk Saya",
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.w600,
            color: Colors.black,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("toko_products")
            .orderBy("createdAt", descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada produk",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: docs.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: .72,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),

            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final id = doc.id;

              final List<dynamic> images = data["images"] ?? [];
              final List<dynamic> combinations = data["combinations"] ?? [];

              // Harga min–max
              double minPrice = 0;
              double maxPrice = 0;

              if (combinations.isNotEmpty) {
                try {
                  final prices = combinations.map((c) {
                    final raw = c["price"];
                    if (raw == null) return 0.0;
                    if (raw is num) return raw.toDouble();
                    return double.tryParse(raw.toString()) ?? 0.0;
                  }).toList();
                  prices.sort();
                  if (prices.isNotEmpty) {
                    minPrice = prices.first;
                    maxPrice = prices.last;
                  }
                } catch (_) {
                  minPrice = 0;
                  maxPrice = 0;
                }
              }

              // Total stok
              int totalStock = 0;
              if (combinations.isNotEmpty) {
                try {
                  totalStock = combinations.fold<int>(
                    0,
                        (sum, c) {
                      final raw = c["stock"];
                      if (raw == null) return sum;
                      if (raw is int) return sum + raw;
                      return sum + (int.tryParse(raw.toString()) ?? 0);
                    },
                  );
                } catch (_) {
                  totalStock = 0;
                }
              }

              // fallback when no combinations: gunakan field stock (jika ada)
              if (totalStock == 0 && data["stock"] != null) {
                final raw = data["stock"];
                if (raw is int) totalStock = raw;
                else totalStock = int.tryParse(raw.toString()) ?? totalStock;
              }

              final description = (data["description"] ?? "").toString().trim();
              final bahan = (data["bahan"] ?? data["ingredients"] ?? "").toString().trim();
              final cara = (data["caraPenggunaan"] ?? data["howToUse"] ?? "").toString().trim();

              return GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    "/product-detail-owner",
                    arguments: id,
                  );
                },

                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.white,
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // FOTO PRODUK
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                              child: Container(
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      images.isNotEmpty && (images.first ?? '').toString().isNotEmpty
                                          ? images.first
                                          : '',
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                  color: images.isNotEmpty && (images.first ?? '').toString().isNotEmpty
                                      ? null
                                      : const Color(0xFFFCE1FF),
                                ),
                                child: (images.isEmpty || (images.first ?? '').toString().isEmpty)
                                    ? const Center(child: Icon(Icons.image, color: Colors.grey, size: 48))
                                    : null,
                              ),
                            ),
                          ),

                          // INFO PRODUK
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data["name"] ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),

                                const SizedBox(height: 2),

                                Text(
                                  data["subName"] ?? data["shortName"] ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  minPrice == 0
                                      ? "-"
                                      : (minPrice == maxPrice)
                                      ? "Rp ${minPrice.toInt()}"
                                      : "Rp ${minPrice.toInt()} - Rp ${maxPrice.toInt()}",
                                  style: const TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  "Stok: $totalStock",
                                  style: const TextStyle(
                                    fontFamily: "Poppins",
                                    fontSize: 12,
                                    color: Colors.black87,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                if (description.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: "Poppins",
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),

                                if (bahan.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      "Bahan: $bahan",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: "Poppins",
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),

                                if (cara.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      "Cara Pakai: $cara",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: "Poppins",
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Admin tools: edit + delete kecil di pojok kanan atas
                    /*if (adminProv.isAdmin)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18, color: Colors.white),
                                onPressed: () {
                                  // navigasi ke edit product admin (pastikan screen/route ada)
                                  Navigator.pushNamed(context, '/admin-edit-product', arguments: id);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.white),
                                onPressed: () async {
                                  final yes = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Hapus produk'),
                                      content: const Text('Yakin ingin menghapus produk ini?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                                        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
                                      ],
                                    ),
                                  );
                                  if (yes == true) {
                                    await FirebaseFirestore.instance.collection('toko_products').doc(id).delete();
                                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk dihapus')));
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),*/
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}