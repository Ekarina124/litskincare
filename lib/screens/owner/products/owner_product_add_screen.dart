// lib/screens/owner/products/owner_product_add_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

//import '../../../models/product_model.dart';
//import '../../../models/variation_combination_model.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/product_firestore_provider.dart';
import '../../../providers/store_profile_provider.dart';
import 'add_variation_screen.dart';
import 'set_price_stock_screen.dart'; // <-- import baru

class OwnerProductAddScreen extends StatefulWidget {
  const OwnerProductAddScreen({super.key});

  @override
  State<OwnerProductAddScreen> createState() => _OwnerProductAddScreenState();
}

class _OwnerProductAddScreenState extends State<OwnerProductAddScreen> {
  static const Color bg = Color(0xFFF4EDFF); // lilac background
  static const Color text = Color(0xFF1F1F1F);
  static const Color purple = Color(0xFFBFA3FF);

  final ImagePicker picker = ImagePicker();
  List<File> localImages = [];

  late TextEditingController _nameC;
  late TextEditingController _shortNameC;
  late TextEditingController _descC;
  late TextEditingController _ingredientsC; // bahan
  late TextEditingController _howToUseC; // cara penggunaan

  bool _isLoading = false;

  int _calculateTotalStock(ProductProvider provider) {
    int total = 0;
    for (final c in provider.combinations) {
      total += (c.stock ?? 0);
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProductProvider>();
    _nameC = TextEditingController(text: provider.productName);
    _shortNameC = TextEditingController(text: provider.productShortName);
    _descC = TextEditingController(text: provider.description);
    _ingredientsC = TextEditingController(text: provider.ingredients);
    _howToUseC = TextEditingController(text: provider.howToUse);
  }

  @override
  void dispose() {
    _nameC.dispose();
    _shortNameC.dispose();
    _descC.dispose();
    _ingredientsC.dispose();
    _howToUseC.dispose();
    super.dispose();
  }

  Future<void> pickImage({bool fromCamera = false}) async {
    final XFile? file = await picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => localImages.add(File(file.path)));
    }
  }

  void _showPickOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Pilih dari Galeri"),
                onTap: () {
                  Navigator.pop(ctx);
                  pickImage(fromCamera: false);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Ambil Foto"),
                onTap: () {
                  Navigator.pop(ctx);
                  pickImage(fromCamera: true);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _removeImageAt(int index) {
    setState(() {
      if (index >= 0 && index < localImages.length) localImages.removeAt(index);
    });
  }

  Widget _inputBox({
    required TextEditingController controller,
    int maxLines = 1,
    String hint = "",
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(border: InputBorder.none, hintText: hint),
      ),
    );
  }

  Future<void> _saveDraft() async {
    final productProv = context.read<ProductProvider>();
    final firestore = context.read<ProductFirestoreProvider>();
    final store = context.read<StoreProfileProvider>();

    if (_nameC.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama produk tidak boleh kosong.")),
      );
      return;
    }

    // set provider fields
    productProv.setProductName(_nameC.text.trim());
    productProv.setShortName(_shortNameC.text.trim());
    productProv.setDescription(_descC.text.trim());
    productProv.setIngredients(_ingredientsC.text.trim());
    productProv.setHowToUse(_howToUseC.text.trim());

    setState(() => _isLoading = true);
    try {
      var base = productProv.toModel();
      var model = base.copyWith(
        storeId: store.id,
        draft: true,
        images: base.images,
      );
      final ok = await firestore.saveProduct(model);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Draft produk berhasil disimpan.")),
        );
        productProv.resetAll();
        setState(() {
          localImages = [];
          _nameC.clear();
          _shortNameC.clear();
          _descC.clear();
          _ingredientsC.clear();
          _howToUseC.clear();
        });
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menyimpan draft produk.")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _posting() async {
    final productProv = context.read<ProductProvider>();
    final firestore = context.read<ProductFirestoreProvider>();
    final store = context.read<StoreProfileProvider>();

    if (store.id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Store belum terdaftar. Silakan isi profil toko dulu."),
        ),
      );
      return;
    }

    // set provider fields
    productProv.setProductName(_nameC.text.trim());
    productProv.setShortName(_shortNameC.text.trim());
    productProv.setDescription(_descC.text.trim());
    productProv.setIngredients(_ingredientsC.text.trim());
    productProv.setHowToUse(_howToUseC.text.trim());

    setState(() => _isLoading = true);
    try {
      List<String> uploadedUrls = [];
      for (final file in localImages) {
        final url = await firestore.uploadProductImage(file);
        if (url.isNotEmpty) uploadedUrls.add(url);
      }

      var base = productProv.toModel();
      var model = base.copyWith(
        storeId: store.id,
        images: uploadedUrls,
        draft: false,
        stock: _calculateTotalStock(productProv),
      );
      final ok = await firestore.saveProduct(model);
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produk berhasil diposting.")),
        );
        productProv.resetAll();
        setState(() {
          localImages = [];
          _nameC.clear();
          _shortNameC.clear();
          _descC.clear();
          _ingredientsC.clear();
          _howToUseC.clear();
        });
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal memposting produk.")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error saat posting: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // open AddVariation screen
  void _openAddVariation() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddVariationScreen()),
    );
  }

  // **DIUBAH**: open SetPriceStockScreen (full screen) instead of modal sheet
  void _openSetPrice() {
    final provider = context.read<ProductProvider>();
    if (provider.combinations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Belum ada variasi. Tambah variasi terlebih dahulu."),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SetPriceStockScreen()),
    ).then((_) {
      // when returning from SetPriceStockScreen provider likely updated.
      // jika perlu boleh panggil setState atau refresh lokal di sini.
      setState(() {});
    });
  }

  // widget: photo box left (main) / right (secondary)
  Widget _photoBoxes() {
    // left: main image (localImages[0] if exists) else placeholder with lilac bg
    Widget left;
    if (localImages.isNotEmpty) {
      left = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 140,
          height: 140,
          child: Image.file(localImages[0], fit: BoxFit.cover),
        ),
      );
    } else {
      left = Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          color: const Color(0xFFFCE1FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Icon(Icons.person, size: 56, color: Colors.grey),
        ),
      );
    }

    // right: if second image exists show it, else show white placeholder with "+ Foto"
    Widget right;
    if (localImages.length > 1) {
      right = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 180,
          height: 140,
          child: Image.file(localImages[1], fit: BoxFit.cover),
        ),
      );
    } else {
      right = GestureDetector(
        onTap: _showPickOptions,
        child: Container(
          width: 180,
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black12.withOpacity(0.03), blurRadius: 6),
            ],
          ),
          child: const Center(
            child: Text(
              "+ Foto",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        GestureDetector(
          onTap: () {
            if (localImages.isEmpty) {
              _showPickOptions();
            } else {
              showModalBottomSheet(
                context: context,
                builder: (ctx) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.photo_library),
                        title: const Text("Ganti Foto Utama"),
                        onTap: () {
                          Navigator.pop(ctx);
                          _showPickOptions();
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.delete),
                        title: const Text("Hapus Foto Utama"),
                        onTap: () {
                          Navigator.pop(ctx);
                          if (localImages.isNotEmpty) _removeImageAt(0);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }
          },
          child: left,
        ),
        const SizedBox(width: 12),
        GestureDetector(onTap: _showPickOptions, child: right),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: const Text(
          "Produk",
          style: TextStyle(
            color: text,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: text),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PHOTO ROW (updated)
                const Text(
                  "Foto Produk",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                _photoBoxes(),
                const SizedBox(height: 18),

                // Nama Produk
                const Text(
                  "Nama Produk",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _inputBox(controller: _nameC, hint: "Masukkan nama produk"),
                const SizedBox(height: 14),

                // Nama Spesifik
                const Text(
                  "Nama Spesifik",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _inputBox(
                  controller: _shortNameC,
                  maxLines: 2,
                  hint: "Contoh: lip matte - vanilla",
                ),
                const SizedBox(height: 14),

                // Deskripsi
                const Text(
                  "Deskripsi Produk",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _inputBox(
                  controller: _descC,
                  maxLines: 4,
                  hint: "Tulis deskripsi singkat produk",
                ),
                const SizedBox(height: 16),

                // Bahan (ingredients) - placed immediately after description per request
                const Text(
                  "Bahan",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _inputBox(
                  controller: _ingredientsC,
                  maxLines: 2,
                  hint: "Tulis bahan produk",
                ),
                const SizedBox(height: 16),

                // Cara Penggunaan (how to use)
                const Text(
                  "Cara Penggunaan",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _inputBox(
                  controller: _howToUseC,
                  maxLines: 3,
                  hint: "Tulis cara penggunaan",
                ),
                const SizedBox(height: 18),

                // Kategori
                const Text(
                  "Kategori",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final selected = await showModalBottomSheet<String>(
                      context: context,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      builder: (ctx) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text("Kosmetik"),
                              onTap: () => Navigator.pop(ctx, "kosmetik"),
                            ),
                            ListTile(
                              title: const Text("Perawatan Kulit"),
                              onTap: () =>
                                  Navigator.pop(ctx, "perawatan kulit"),
                            ),
                          ],
                        );
                      },
                    );
                    if (selected != null) provider.setCategory(selected);
                  },
                  child: Container(
                    height: 46,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      provider.category.isEmpty
                          ? "kosmetik"
                          : provider.category,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Variasi summary
                const Text(
                  "Variasi",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (provider.variations.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Belum ada variasi",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextButton(
                          onPressed: _openAddVariation,
                          child: const Text("Tambah"),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: provider.variations.map((v) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.name ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: v.options.map<Widget>((opt) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          opt.name,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: _openAddVariation,
                              child: const Text("Edit"),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 12),

                // Atur Harga & Stok button (disabled if no combos)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: provider.combinations.isEmpty
                            ? null
                            : _openSetPrice,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          "Atur Harga & Stok",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Action buttons (Simpan, Posting) styled like image
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isLoading ? null : _saveDraft,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          "Simpan (Draft)",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isLoading ? null : _posting,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          "Posting",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),

          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(color: purple),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: purple,
        onPressed: _showPickOptions,
        child: const Icon(Icons.add_a_photo, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
