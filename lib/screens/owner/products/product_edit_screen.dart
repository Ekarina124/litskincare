import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../../../providers/product_firestore_provider.dart';
import '../../../models/product_model.dart';
import '../../../models/variation_combination_model.dart';
//import '../../../providers/store_profile_provider.dart';

class ProductEditScreen extends StatefulWidget {
  final String productId;

  const ProductEditScreen({super.key, required this.productId});

  @override
  State<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  static const Color lilac = Color(0xFFF4EDFF);

  final nameC = TextEditingController();
  String ownerId = '';
  final shortNameC = TextEditingController();
  final descC = TextEditingController();
  final categoryC = TextEditingController();

  List<String> images = [];
  List<Map<String, dynamic>> combinations = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProduct();
  }

  Future<void> loadProduct() async {
    final doc = await FirebaseFirestore.instance
        .collection("toko_products")
        .doc(widget.productId)
        .get();

    final data = doc.data() ?? {};
    ownerId = data['ownerId'] ?? '';
    nameC.text = data["name"] ?? "";
    shortNameC.text = data["shortName"] ?? "";
    descC.text = data["description"] ?? "";
    categoryC.text = data["category"] ?? "";
    images = List<String>.from(data["images"] ?? []);
    combinations = List<Map<String, dynamic>>.from(
      (data["combinations"] ?? []).map((e) => Map<String, dynamic>.from(e)),
    );

    setState(() => loading = false);
  }

  Future<void> saveProduct() async {
    final firestore = context.read<ProductFirestoreProvider>();
    //final store = context.read<StoreProfileProvider>();

    final model = ProductModel(
      id: widget.productId,
      ownerId: ownerId, // atau ambil dari StoreProfileProvider
      name: nameC.text,
      subName: shortNameC.text,
      description: descC.text,
      category: categoryC.text,
      images: images,

      // ⬇️ INI WAJIB SESUAI MODEL
      variations: const [], // ⬅️ KOSONG, tapi WAJIB ADA
      combinations: _mapToCombinationModel(combinations),

      draft: false,
      //createdAt: Timestamp.now(), // ⬅️ WAJIB ADA
    );

    final ok = await firestore.updateProduct(model);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? "Produk berhasil diperbarui" : "Gagal memperbarui produk",
        ),
      ),
    );

    if (ok) Navigator.pop(context);
  }

  List<VariationCombinationModel> _mapToCombinationModel(
    List<Map<String, dynamic>> raw,
  ) {
    return raw.map((e) {
      final label = (e['label'] ?? '').toString();

      return VariationCombinationModel(
        id: (e['id'] ?? '').toString(),
        label: label.isEmpty ? 'Variasi' : label,
        optionLabel: label.isEmpty ? 'Variasi' : label,
        optionNames: const [], // ⬅️ jangan null kalau model non-nullable
        optionIds: const [],
        price: (e['price'] as num?)?.toDouble() ?? 0.0,
        stock: (e['stock'] as num?)?.toInt() ?? 0,
        imageUrl: e['imageUrl'],
      );
    }).toList();
  }

  /*Future<void> saveProduct() async {
    await FirebaseFirestore.instance
        .collection("toko_products")
        .doc(widget.productId)
        .update({
      "name": nameC.text,
      "shortName": shortNameC.text,
      "description": descC.text,
      "category": categoryC.text,
      "images": images,
      "combinations": combinations,
      "updatedAt": DateTime.now(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Produk berhasil diperbarui")),
    );

    Navigator.pop(context);
  }*/

  // --------- TAMBAH / HAPUS VARIASI ---------

  void _addCombination() {
    setState(() {
      combinations.add({
        "id": DateTime.now().millisecondsSinceEpoch.toString(),
        "label": "Variasi ${combinations.length + 1}",
        "price": 0.0,
        "stock": 0,
      });
    });
  }

  void _removeCombination(int index) {
    setState(() {
      combinations.removeAt(index);
    });
  }

  // --------- CHIP WARNA DARI COMBINATIONS ---------

  Widget _shadePreviewFromCombinations() {
    if (combinations.isEmpty) return const SizedBox.shrink();

    const List<Color> shadeColors = [
      Color(0xFFFFC1CC),
      Color(0xFFFFE4B5),
      Color(0xFFB2F2BB),
      Color(0xFFB2E0F2),
      Color(0xFFD4C2FF),
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: List.generate(combinations.length, (i) {
        final color = shadeColors[i % shadeColors.length];
        final label = combinations[i]["label"] ?? "Shade ${i + 1}";

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.black87),
          ),
        );
      }),
    );
  }

  // --------- UI CARD VARIASI ---------

  Widget _comboCard(int index) {
    final c = combinations[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "${index + 1}. ${c["label"] ?? ""}",
                style: const TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _removeCombination(index),
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // HARGA
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Harga",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextFormField(
                      initialValue: (c["price"] ?? 0).toString(),
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        final val = double.tryParse(v) ?? 0.0;
                        combinations[index]["price"] = val;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // STOK
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Stok",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextFormField(
                      initialValue: (c["stock"] ?? 0).toString(),
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        final val = int.tryParse(v) ?? 0;
                        combinations[index]["stock"] = val;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------- BUILD ---------

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: lilac,
      appBar: AppBar(
        backgroundColor: lilac,
        elevation: 0,
        title: const Text(
          "Edit Produk",
          style: TextStyle(fontFamily: "Poppins"),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 8),

            _inputField("Nama Produk", nameC),
            const SizedBox(height: 14),
            _inputField("Nama Pendek", shortNameC),
            const SizedBox(height: 14),
            _inputField("Deskripsi", descC, maxLines: 4),
            const SizedBox(height: 14),
            _inputField("Kategori", categoryC),
            const SizedBox(height: 16),

            // CHIP WARNA DARI COMBINATIONS
            Align(
              alignment: Alignment.centerLeft,
              child: _shadePreviewFromCombinations(),
            ),
            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Variasi Produk",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 12),

            Column(
              children: List.generate(
                combinations.length,
                (i) => _comboCard(i),
              ),
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addCombination,
                icon: const Icon(Icons.add),
                label: const Text(
                  "Tambah Variasi",
                  style: TextStyle(fontFamily: "Poppins"),
                ),
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: saveProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8E5BE8),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "Simpan Perubahan",
                style: TextStyle(fontFamily: "Poppins"),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _inputField(
    String title,
    TextEditingController c, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: "Poppins",
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }
}
