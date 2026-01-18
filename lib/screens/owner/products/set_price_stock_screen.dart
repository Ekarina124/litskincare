// lib/screens/owner/products/set_price_stock_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../../providers/product_provider.dart';
import '../../../providers/product_firestore_provider.dart';
//import '../../../providers/store_profile_provider.dart';
import '../../../models/variation_combination_model.dart';

class SetPriceStockScreen extends StatefulWidget {
  const SetPriceStockScreen({super.key});

  @override
  State<SetPriceStockScreen> createState() => _SetPriceStockScreenState();
}

class _SetPriceStockScreenState extends State<SetPriceStockScreen> {
  // colours (sesuaikan kalau perlu)
  static const Color backgroundLilac = Color(0xFFF4EDFF);
  static const Color cardBg = Colors.white;
  static const Color softPurpleField = Color(0xFFF3E9FF);
  static const List<Color> placeholderColors = [
    Color(0xFFF4E9FF),
    Color(0xFFFFF0E6),
    Color(0xFFEFF8F4),
  ];

  final ImagePicker _picker = ImagePicker();
  final Map<String, TextEditingController> priceC = {};
  final Map<String, TextEditingController> stockC = {};

  // menyimpan file lokal untuk setiap combo id sementara
  final Map<String, File?> localComboImage = {};

  @override
  void initState() {
    super.initState();
    // init controllers jika provider sudah ada
    try {
      final combos = context.read<ProductProvider>().combinations;
      for (final c in combos) {
        priceC[c.id] = TextEditingController(text: (c.price ?? 0).toString());
        stockC[c.id] = TextEditingController(text: (c.stock ?? 0).toString());
        localComboImage[c.id] = null;
      }
    } catch (_) {}
  }
  
  /*Future<void> _saveProductToFirestore() async {
  final provider = context.read<ProductProvider>();
  final firestore = context.read<ProductFirestoreProvider>();
  final store = context.read<StoreProfileProvider>();

  final model = provider.toModel().copyWith(
    ownerId: store.id,
    draft: false,
    stock: provider.combinations.fold<int>(
      0,
      (sum, c) => sum + (c.stock ?? 0),
    ),
  );

  await firestore.saveProduct(model);
}*/


  @override
  void dispose() {
    for (final ctl in priceC.values) ctl.dispose();
    for (final ctl in stockC.values) ctl.dispose();
    super.dispose();
  }

  void _ensureControllers(List<VariationCombinationModel> combos) {
    for (final c in combos) {
      priceC.putIfAbsent(
        c.id,
        () => TextEditingController(text: (c.price ?? 0).toString()),
      );
      stockC.putIfAbsent(
        c.id,
        () => TextEditingController(text: (c.stock ?? 0).toString()),
      );
      localComboImage.putIfAbsent(c.id, () => null);
    }
  }

  Future<void> _pickComboImage(String comboId) async {
    final picked = await showModalBottomSheet<XFile?>(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Pilih dari Galeri"),
                onTap: () async {
                  final f = await _picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 80,
                  );
                  Navigator.pop(context, f);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Ambil Foto"),
                onTap: () async {
                  final f = await _picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 80,
                  );
                  Navigator.pop(context, f);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (picked != null) {
      setState(() => localComboImage[comboId] = File(picked.path));
    }
  }

  Widget _thumbnailWidget(VariationCombinationModel combo, int idx) {
    // coba ambil image url dari model jika ada (nama field bisa image/imageUrl)
    String imageUrl = '';
    try {
      final dyn = combo as dynamic;
      imageUrl = (dyn.image ?? dyn.imageUrl ?? '').toString();
    } catch (_) {
      imageUrl = '';
    }

    final local = localComboImage[combo.id];
    final bgColor = placeholderColors[idx % placeholderColors.length];

    if (local != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(local, width: 64, height: 64, fit: BoxFit.cover),
      );
    }

    if (imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          imageUrl,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.image, color: Colors.grey),
            );
          },
        ),
      );
    }

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Center(child: Icon(Icons.image, color: Colors.white70)),
    );
  }

  /// saat simpan: upload semua image lokal yang ada, lalu coba update provider/combo image.
  Future<void> _uploadImagesAndSave() async {
    final provider = context.read<ProductProvider>();
    final firestore = context.read<ProductFirestoreProvider>();

    // upload in sequence (simple)
    final Map<String, String> uploadedUrls = {};

    for (final entry in localComboImage.entries) {
      final comboId = entry.key;
      final file = entry.value;
      if (file == null) continue;
      try {
        // ProductFirestoreProvider harus punya method uploadProductImage(File)
        final url = await firestore.uploadProductImage(file);
        if (url.isNotEmpty) uploadedUrls[comboId] = url;
      } catch (e) {
        debugPrint('Upload error for $comboId : $e');
      }
    }

    // update provider: price/stock always; image jika provider mendukung update
    for (final combo in provider.combinations) {
      final pid = combo.id;
      final p = double.tryParse(priceC[pid]?.text ?? '') ?? 0.0;
      final s = int.tryParse(stockC[pid]?.text ?? '') ?? 0;
      try {
        provider.updateCombinationPriceStock(pid, price: p, stock: s);
      } catch (_) {}

      if (uploadedUrls.containsKey(pid)) {
        final url = uploadedUrls[pid]!;
        // try to update combination image via provider if method exists
        try {
          // many providers do not have this method, so wrap in try/catch
          final fn = (provider as dynamic).updateCombinationImage;
          if (fn != null) {
            // expected signature: updateCombinationImage(String comboId, String url)
            (provider as dynamic).updateCombinationImage(pid, url);
          }
        } catch (_) {
          // fallback: do nothing (image uploaded but not saved into provider)
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final combos = provider.combinations;
    _ensureControllers(combos);

    return Scaffold(
      backgroundColor: backgroundLilac,
      appBar: AppBar(
        backgroundColor: backgroundLilac,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          "Atur Harga & Stok",
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black87),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        child: combos.isEmpty
            ? const Center(
                child: Text(
                  "Belum ada variasi. Tambah variasi dulu.",
                  style: TextStyle(color: Colors.black54),
                ),
              )
            : ListView.separated(
                itemCount: combos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  final combo = combos[i];

                  // label fallback
                  String label = '-';

                  try {
                    final dyn = combo as dynamic;

                    if ((dyn.optionLabel ?? '').toString().trim().isNotEmpty) {
                      label = dyn.optionLabel.toString();
                    } else if (dyn.optionNames != null &&
                        dyn.optionNames is List &&
                        (dyn.optionNames as List).isNotEmpty) {
                      label = (dyn.optionNames as List).join(' / ');
                    } else {
                      label = dyn.label?.toString() ?? '-';
                    }
                  } catch (_) {
                    label = combo.label?.toString() ?? '-';
                  }

                  final priceController = priceC[combo.id]!;
                  final stockController = stockC[combo.id]!;

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12.withOpacity(0.03),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => _pickComboImage(combo.id),
                          child: _thumbnailWidget(combo, i),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      height: 44,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: softPurpleField,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          const Text(
                                            "Rp ",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Expanded(
                                            child: TextField(
                                              controller: priceController,
                                              keyboardType:
                                                  const TextInputType.numberWithOptions(
                                                    decimal: true,
                                                  ),
                                              decoration: const InputDecoration(
                                                border: InputBorder.none,
                                                isDense: true,
                                                hintText: "0",
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SizedBox(
                                    width: 72,
                                    child: Container(
                                      height: 44,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: softPurpleField,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: TextField(
                                        controller: stockController,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          border: InputBorder.none,
                                          isDense: true,
                                          hintText: "0",
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
      bottomSheet: Container(
        color: backgroundLilac,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: BorderSide(color: Colors.grey.shade300),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Batal",
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  // upload images (if ada) dan simpan price/stock (juga coba simpan image ke provider jika method ada)
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) =>
                        const Center(child: CircularProgressIndicator()),
                  );
                  try {
                    await _uploadImagesAndSave();
                    //await _saveProductToFirestore(); 
                    Navigator.pop(context); // close loading
                    Navigator.pop(context); // close screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Harga, stok, dan gambar (jika ada) tersimpan.",
                        ),
                      ),
                    );
                  } catch (e) {
                    Navigator.pop(context); // close loading
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Gagal menyimpan: $e")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Simpan",
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
