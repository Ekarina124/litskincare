import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/product_provider.dart';
import '../../../providers/product_firestore_provider.dart';
import '../../../providers/store_profile_provider.dart';
import '../../../models/product_model.dart';

class ProductPreviewScreen extends StatelessWidget {
  const ProductPreviewScreen({super.key});

  static const Color lilac = Color(0xFFF4EDFF);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final store = context.watch<StoreProfileProvider>();
    final firestore = context.read<ProductFirestoreProvider>();

    final ProductModel localModel = provider.toModel();

    return Scaffold(
      backgroundColor: lilac,
      appBar: AppBar(
        backgroundColor: lilac,
        elevation: 0,
        title: const Text(
          "Preview Produk",
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (localModel.images.isNotEmpty)
            SizedBox(
              height: 220,
              child: PageView(
                children: localModel.images.map((img) {
                  return Container(
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: Colors.white,
                      image: DecorationImage(
                        image: NetworkImage(img),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                }).toList(),
              ),
            )
          else
            Container(
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.white,
              ),
              child: const Center(
                child: Icon(Icons.image_not_supported, size: 50),
              ),
            ),

          const SizedBox(height: 24),

          Text(
            localModel.name.isEmpty ? '-' : localModel.name,
            style: const TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            localModel.subName.isEmpty ? '-' : localModel.subName,
            style: const TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "Kategori: ${localModel.category.isEmpty ? '-' : localModel.category}",
              style: const TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Deskripsi",
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            localModel.description.isEmpty ? '-' : localModel.description,
            style: const TextStyle(fontFamily: "Poppins", fontSize: 13),
          ),

          const SizedBox(height: 16),
          const Text(
            "Bahan :",
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            localModel.ingredients.isEmpty ? '-' : localModel.ingredients,
            style: const TextStyle(fontFamily: "Poppins", fontSize: 13),
          ),
          const SizedBox(height: 12),

          const Text(
            "Cara Penggunaan :",
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            localModel.howToUse.isEmpty ? '-' : localModel.howToUse,
            style: const TextStyle(fontFamily: "Poppins", fontSize: 13),
          ),

          const SizedBox(height: 24),

          if (localModel.combinations.isNotEmpty) ...[
            const Text(
              "Variasi Produk",
              style: TextStyle(
                fontFamily: "Poppins",
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...localModel.combinations.map((c) {
              final dyn = c as dynamic;
              String comboLabel;
              try {
                if (dyn.label != null && (dyn.label as String).isNotEmpty) {
                  comboLabel = dyn.label as String;
                } else if (dyn.optionNames != null &&
                    dyn.optionNames is List &&
                    (dyn.optionNames as List).isNotEmpty) {
                  comboLabel = (dyn.optionNames as List).join(" / ");
                } else {
                  comboLabel = '-';
                }
              } catch (_) {
                try {
                  comboLabel =
                      (dyn.optionNames != null &&
                          dyn.optionNames is List &&
                          (dyn.optionNames as List).isNotEmpty)
                      ? (dyn.optionNames as List).join(" / ")
                      : '-';
                } catch (_) {
                  comboLabel = '-';
                }
              }

              final priceValue = c.price ?? 0;
              final priceText = (priceValue % 1 == 0)
                  ? priceValue.toInt().toString()
                  : priceValue.toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          comboLabel,
                          style: const TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Stok: ${c.stock ?? 0}",
                          style: const TextStyle(
                            fontFamily: "Poppins",
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "Rp $priceText",
                      style: const TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ],
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        color: lilac,
        child: ElevatedButton(
          onPressed: () async {
            if (store.id.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Profil toko belum disimpan. Isi data toko di halaman Verifikasi terlebih dahulu.",
                  ),
                ),
              );
              return;
            }

            // ambil model dari provider, sertakan bahan & cara penggunaan
            final ProductModel finalModel = provider
                .toModel(ownerId: store.id)
                .copyWith(
                  images: provider.toModel().images,
                  draft: false,
                  ingredients: provider.ingredients,
                  howToUse: provider.howToUse,
                );

            final success = await firestore.saveProduct(finalModel);
            if (success) {
              provider.resetAll();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Produk berhasil diposting")),
              );
              Navigator.pushNamedAndRemoveUntil(
                context,
                "/owner-info-toko",
                (_) => false,
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Gagal menyimpan produk, coba lagi."),
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Post Produk",
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
