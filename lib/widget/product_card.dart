// lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../screens/toko/toko_product_detail.dart'; // ✔ FIX IMPORT

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final double imageHeight;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.imageHeight = 120,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap ??
                () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      TokoProductDetail(productId: product.id), // ✔ FIX NAV
                ),
              );
            },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black12.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // FOTO PRODUK
              Container(
                height: imageHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: product.images.isNotEmpty
                      ? Colors.transparent
                      : const Color(0xFFFCE1FF),
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      topRight: Radius.circular(14)),
                ),
                child: product.images.isNotEmpty
                    ? ClipRRect(
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(14),
                      topRight: Radius.circular(14)),
                  child: Image.network(
                    product.images.first,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: imageHeight,
                  ),
                )
                    : const Center(
                  child: Icon(
                    Icons.image,
                    color: Colors.grey,
                    size: 36,
                  ),
                ),
              ),

              // INFO PRODUK
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Stok ${product.stock}",
                      style:
                      const TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product.price > 0
                              ? "Rp ${product.price.toInt()}"
                              : "-",
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        PopupMenuButton<int>(
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 1, child: Text("Edit")),
                            PopupMenuItem(value: 2, child: Text("Hapus")),
                          ],
                          onSelected: (v) {
                            if (v == 1) {
                              Navigator.pushNamed(
                                context,
                                '/owner-products/edit',
                                arguments: product.id,
                              );
                            } else if (v == 2) {
                              // show dialog delete
                            }
                          },
                        ),
                      ],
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
}