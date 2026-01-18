// lib/screens/owner/products/owner_products_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
//import 'package:firebase_auth/firebase_auth.dart';
import '../../../providers/store_profile_provider.dart';

import '../../../models/product_model.dart';
import '../../../providers/product_firestore_provider.dart';
import 'product_edit_screen.dart';
import 'owner_product_add_screen.dart';

// ✔ FIX IMPORT (BUKAN lagi product_detail_screen.dart)
import '../../toko/toko_product_detail.dart';

class OwnerProductsScreen extends StatelessWidget {
  const OwnerProductsScreen({super.key});

  static const Color bgColor = Color(0xFFF4EDFF);
  static const Color purple = Color(0xFFBFA3FF);
  static const Color textColor = Color(0xFF1F1F1F);

  Color _bgColorForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains("kosmetik")) {
      return const Color(0xFFFCE1FF);
    } else {
      return const Color(0xFFDFFFE9);
    }
  }

  IconData _iconForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains("kosmetik")) {
      return Icons.face_retouching_natural;
    } else {
      return Icons.spa;
    }
  }

  Widget _leftPanel(ProductModel p) {
    final bg = _bgColorForCategory(p.category);
    final icon = _iconForCategory(p.category);

    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(14),
          bottomLeft: Radius.circular(14),
        ),
      ),
      child: Icon(icon, size: 42, color: Colors.grey.shade700),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProfileProvider>();
    final firestore = context.read<ProductFirestoreProvider>();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Produk Toko",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: StreamBuilder<List<ProductModel>>(
          stream: store.id.isEmpty
              ? const Stream.empty()
              : firestore.getProductsByStore(store.id),

          builder: (context, snapshot) {
            if (store.id.isEmpty) {
              return const Center(child: Text("Profil toko belum tersedia."));
            }

            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: purple),
              );
            }

            final products = snapshot.data!;
            if (products.isEmpty) {
              return const Center(
                child: Text(
                  "Belum ada produk.\nKlik tombol + untuk menambah.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.black54),
                ),
              );
            }

            return ListView.separated(
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final p = products[i];

                return Dismissible(
                  key: ValueKey(p.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    alignment: Alignment.centerRight,
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  confirmDismiss: (direction) async {
                    final bool? confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) {
                        return AlertDialog(
                          title: const Text("Hapus produk?"),
                          content: Text(
                            "Apakah kamu yakin ingin menghapus produk \"${p.name}\"?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text("Batal"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              child: const Text("Hapus"),
                            ),
                          ],
                        );
                      },
                    );

                    if (confirm == true) {
                      final ok = await firestore.deleteProduct(p.id);
                      if (!context.mounted) return false;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok ? "Produk dihapus." : "Gagal menghapus produk.",
                          ),
                        ),
                      );
                      return ok;
                    }
                    return false;
                  },

                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TokoProductDetail(productId: p.id), // ✔ FIXED
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(14),
                                bottomLeft: Radius.circular(14),
                              ),
                              child: _leftPanel(p),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      p.subName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        if (p.price > 0)
                                          Text(
                                            "Rp ${p.price.toInt()}",
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        const Spacer(),
                                        Text(
                                          "Stok ${p.stock}",
                                          style: const TextStyle(
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductEditScreen(productId: p.id),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: purple,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OwnerProductAddScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
