// lib/screens/owner/products/toko_product_detail.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import '/services/cart_service.dart'; // pastikan path ini sesuai projectmu

class TokoProductDetail extends StatefulWidget {
  final String productId;
  const TokoProductDetail({super.key, required this.productId});

  @override
  State<TokoProductDetail> createState() => _TokoProductDetailState();
}

class _TokoProductDetailState extends State<TokoProductDetail> {
  Map<String, dynamic>? product;
  bool loading = true;
  int selectedComboIndex = -1; // -1 = no combos
  int qty = 1; // this is a local variable updated by QuantitySelector via callback

  // stream for realtime product updates
  Stream<DocumentSnapshot<Map<String, dynamic>>> get _productStream =>
      FirebaseFirestore.instance.collection('toko_products').doc(widget.productId).snapshots();

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    try {
      final doc =
      await FirebaseFirestore.instance.collection('toko_products').doc(widget.productId).get();
      if (!mounted) return;
      final data = doc.data() ?? <String, dynamic>{};

      // normalize lists
      final images = (data['images'] is List)
          ? List<String>.from((data['images'] as List).map((e) => (e ?? '').toString()))
          : <String>[];
      final combos = (data['combinations'] is List)
          ? List<Map<String, dynamic>>.from((data['combinations'] as List)
          .map((e) => Map<String, dynamic>.from(e ?? {})))
          : <Map<String, dynamic>>[];

      setState(() {
        product = Map<String, dynamic>.from(data);
        product!['images'] = images;
        product!['combinations'] = combos;
        loading = false;
        selectedComboIndex = combos.isNotEmpty ? 0 : -1;
      });
    } catch (e) {
      debugPrint('Error load product: $e');
      if (!mounted) return;
      setState(() {
        loading = false;
        product = null;
      });
    }
  }

  Widget _assetPlaceholderForIndex(int idx, {double size = 72}) {
    final colors = [const Color(0xFFefe5ff), const Color(0xFFfdebd6), const Color(0xFFe6f7ff)];
    final bg = colors[(idx % colors.length).abs()];
    return Container(
      color: bg,
      child: Center(
        child: Icon(Icons.image, size: size * 0.5, color: Colors.grey.shade600),
      ),
    );
  }

  Widget _networkImageOrPlaceholder(String? url, int idx) {
    if (url != null && url.trim().isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        loadingBuilder: (ctx, child, prog) {
          if (prog == null) return child;
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        },
        errorBuilder: (_, __, ___) => _assetPlaceholderForIndex(idx),
      );
    } else {
      return _assetPlaceholderForIndex(idx);
    }
  }

  Widget _imageBox() {
    final images = List<String>.from(product?['images'] ?? []);
    if (selectedComboIndex >= 0) {
      final combos = List<Map<String, dynamic>>.from(product?['combinations'] ?? []);
      if (selectedComboIndex < combos.length) {
        final img = (combos[selectedComboIndex]['image'] ?? '').toString();
        if (img.isNotEmpty) {
          return GestureDetector(onTap: () {}, child: _networkImageOrPlaceholder(img, selectedComboIndex));
        }
      }
    }

    if (images.isNotEmpty && images.first.trim().isNotEmpty) {
      return GestureDetector(onTap: () {}, child: _networkImageOrPlaceholder(images.first, 0));
    }
    return GestureDetector(onTap: () {}, child: _assetPlaceholderForIndex(selectedComboIndex));
  }

  Widget _variationSmallTile(int i, Map<String, dynamic> combo) {
    final label = (combo['label'] ?? 'Var ${i + 1}').toString();
    final img = (combo['image'] ?? '').toString();
    final selected = selectedComboIndex == i;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedComboIndex = i;
          qty = 1;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 140,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6B32D0) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black12.withOpacity(0.03), blurRadius: 6)],
        ),
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: const Color(0xFFefe5ff)),
            clipBehavior: Clip.hardEdge,
            child: img.isNotEmpty
                ? Image.network(img, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey))
                : const Icon(Icons.image, color: Colors.grey),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600)),
          ),
        ]),
      ),
    );
  }

  String _formatCurrency(num v) {
    final s = v.toInt().toString();
    final sb = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final pos = s.length - i;
      sb.write(s[i]);
      if (pos > 1 && pos % 3 == 1) sb.write('.');
    }
    return sb.toString();
  }

  // format time helper (used for reviews)
  String _formatTime(dynamic ts) {
    try {
      DateTime dt;
      if (ts is Timestamp) dt = ts.toDate().toLocal();
      else if (ts is DateTime) dt = ts.toLocal();
      else if (ts is Map && ts['_seconds'] != null) dt = DateTime.fromMillisecondsSinceEpoch((ts['_seconds'] as int) * 1000);
      else return '';
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inDays >= 1) return '${dt.day}/${dt.month}/${dt.year}';
      if (diff.inHours >= 1) return '${diff.inHours} jam lalu';
      if (diff.inMinutes >= 1) return '${diff.inMinutes} menit lalu';
      return 'Baru saja';
    } catch (_) {
      return '';
    }
  }

  // get material/bahan robustly from multiple keys
  String _getMaterialFieldFromMap(Map<String, dynamic> map) {
    final keysToTry = ['material', 'bahan', 'ingredients', 'ingredientsText'];
    for (final k in keysToTry) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return '-';
  }

  String _getHowToUseFieldFromMap(Map<String, dynamic> map) {
    final keysToTry = ['howToUse', 'caraPenggunaan', 'how_to_use', 'usage'];
    for (final k in keysToTry) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return '-';
  }

  // ---------------- Reviews logic ----------------

  Future<void> _addReview({required String reviewerName, required int rating, required String message}) async {
    final docRef = FirebaseFirestore.instance.collection('toko_products').doc(widget.productId);
    final authorId = FirebaseAuth.instance.currentUser?.uid;

    final newReview = <String, dynamic>{
      'reviewerName': reviewerName,
      'rating': rating,
      'message': message,
      'createdAt': Timestamp.now(),
      if (authorId != null) 'authorId': authorId,
    };

    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(docRef);
        if (!snap.exists) {
          tx.set(docRef, {
            'reviews': [newReview],
            'createdAt': Timestamp.now(),
          }, SetOptions(merge: true));
          return;
        }
        final data = snap.data()!;
        final List<dynamic> existing = data['reviews'] is List ? List.from(data['reviews']) : <dynamic>[];
        existing.add(newReview);
        tx.update(docRef, {'reviews': existing});
      });

      await _loadProduct();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ulasan berhasil ditambahkan.')));
    } catch (e, st) {
      debugPrint('Error adding review: $e\n$st');
      final msg = (e is FirebaseException) ? '${e.code}: ${e.message}' : e.toString();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menambahkan ulasan. ($msg)')));
    }
  }

  double _computeAverageRatingFromList(List<dynamic> arr) {
    if (arr.isEmpty) return 0.0;
    double s = 0;
    int count = 0;
    for (final a in arr) {
      try {
        final r = a is Map ? (a['rating'] ?? 0) : (a is num ? a : 0);
        final val = r is num ? r.toDouble() : double.tryParse(r.toString()) ?? 0.0;
        s += val;
        count++;
      } catch (_) {}
    }
    return count == 0 ? 0.0 : s / count;
  }

  void _showAddReviewDialog({String? initialName}) {
    final nameC = TextEditingController(text: initialName ?? '');
    final msgC = TextEditingController();
    int dialogRating = 5;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx2, setStateDialog) {
          return AlertDialog(
            title: const Text('Tambah Ulasan'),
            content: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Nama (ditampilkan)')),
                const SizedBox(height: 8),
                Row(children: List.generate(5, (i) {
                  final idx = i + 1;
                  return IconButton(
                    onPressed: () {
                      setStateDialog(() {
                        dialogRating = idx;
                      });
                    },
                    icon: Icon(idx <= dialogRating ? Icons.star : Icons.star_border, color: Colors.amber),
                  );
                })),
                TextField(controller: msgC, maxLines: 4, decoration: const InputDecoration(labelText: 'Ulasan')),
              ]),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () {
                  final name = nameC.text.trim().isEmpty ? 'Anonim' : nameC.text.trim();
                  final msg = msgC.text.trim();
                  final rat = dialogRating;
                  Navigator.pop(ctx);
                  _addReview(reviewerName: name, rating: rat, message: msg);
                },
                child: const Text('Kirim'),
              ),
            ],
          );
        });
      },
    );
  }

  bool _shouldShowSeeMore(String text) {
    if (text.trim().isEmpty) return false;
    return text.trim().length > 80 || text.contains('\n');
  }

  // ---------------- Cart helpers ----------------

  /// Add to cart and optionally redirect to /cart.
  Future<void> _addToCartDirectly({
    required String name,
    required String brand,
    required int price,
    String? imageUrl,
    required int qtyToAdd,
    bool redirectToCart = true, // default: redirect after add
  }) async {
    final item = CartItem(name: name, brand: brand, price: price, imageUrl: imageUrl, qty: qtyToAdd < 1 ? 1 : qtyToAdd);
    CartService.instance.add(item);
    debugPrint('DEBUG: added to cart -> ${item.name} x${item.qty} (rows=${CartService.instance.items.length}, count=${CartService.instance.itemCount})');
    if (!mounted) return;
    // show snackbar, then navigate if requested
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Berhasil menambahkan ${item.qty} x ${item.name} ke tas')));
    if (redirectToCart) {
      // small delay so snackbar is visible briefly before navigation
      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      Navigator.pushNamed(context, '/cart');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _productStream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        if (!snap.hasData || snap.data == null || (!snap.data!.exists && product == null)) {
          if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
          if (product == null) return Scaffold(body: Center(child: Text('Produk tidak ditemukan', style: Theme.of(context).textTheme.bodyLarge)));
        } else {
          final fresh = snap.data!.data() ?? <String, dynamic>{};
          final images = (fresh['images'] is List) ? List<String>.from((fresh['images'] as List).map((e) => (e ?? '').toString())) : <String>[];
          final combos = (fresh['combinations'] is List) ? List<Map<String, dynamic>>.from((fresh['combinations'] as List).map((e) => Map<String, dynamic>.from(e ?? {}))) : <Map<String, dynamic>>[];
          product = Map<String, dynamic>.from(fresh);
          product!['images'] = images;
          product!['combinations'] = combos;
          if (selectedComboIndex >= product!['combinations'].length) selectedComboIndex = product!['combinations'].isNotEmpty ? 0 : -1;
          loading = false;
        }

        if (product == null) return Scaffold(body: Center(child: Text('Produk tidak ditemukan', style: Theme.of(context).textTheme.bodyLarge)));

        final combos = List<Map<String, dynamic>>.from(product!['combinations'] ?? []);
        final price = (selectedComboIndex >= 0 && combos.isNotEmpty) ? (combos[selectedComboIndex]['price'] ?? product!['price'] ?? 0) : (product!['price'] ?? 0);
        final stock = (selectedComboIndex >= 0 && combos.isNotEmpty) ? (combos[selectedComboIndex]['stock'] ?? 0) : (product!['stock'] ?? 0);

        final name = (product!['name'] ?? '').toString();
        final brand = (product!['brand'] ?? '').toString();
        final description = (product!['description'] ?? '').toString();
        final storeName = (product!['storeName'] ?? 'Toko').toString();
        final storeId = (product!['storeId'] ?? '').toString();

        final material = _getMaterialFieldFromMap(product!);
        final howToUse = _getHowToUseFieldFromMap(product!);

        // reviews list from doc field
        final reviewsList = (product!['reviews'] is List) ? List<dynamic>.from(product!['reviews']) : <dynamic>[];
        final avgRating = _computeAverageRatingFromList(reviewsList);

        // image to send to cart (combo image preferred)
        final mainImage = (product!['images'] is List && (product!['images'] as List).isNotEmpty) ? (product!['images'] as List).first.toString() : null;
        final comboImage = (selectedComboIndex >= 0 && combos.isNotEmpty && combos[selectedComboIndex]['image'] != null) ? combos[selectedComboIndex]['image'].toString() : null;
        final imageForCart = comboImage?.isNotEmpty == true ? comboImage : (mainImage?.isNotEmpty == true ? mainImage : null);

        return Scaffold(
          backgroundColor: const Color(0xFFF4EDFF),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF4EDFF),
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.black87),
            title: Text(name.isEmpty ? 'Produk' : name, style: const TextStyle(fontWeight: FontWeight.w700)),
            actions: [
              IconButton(icon: const Icon(Icons.share, color: Colors.black87), onPressed: () {}),
              // badge-enabled keranjang (buka /cart). AnimatedBuilder listens CartService.instance
              AnimatedBuilder(
                animation: CartService.instance,
                builder: (ctx, _) {
                  final count = CartService.instance.itemCount;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black87),
                        onPressed: () => Navigator.pushNamed(context, '/cart'),
                      ),
                      if (count > 0)
                        Positioned(
                          right: 6,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              count.toString(),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // top image + info row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 140, height: 140, child: _imageBox())),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (brand.isNotEmpty) Text(brand.toUpperCase(), style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Row(children: [
                        Row(children: List.generate(5, (i) {
                          final filled = i < avgRating.round();
                          return Icon(Icons.star, size: 14, color: filled ? Colors.amber : Colors.grey.shade300);
                        })),
                        const SizedBox(width: 8),
                        Text('Rp ${_formatCurrency(price)}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF6B32D0))),
                      ]),
                      const SizedBox(height: 8),
                      Text('Stok: $stock', style: const TextStyle(color: Colors.black54)),
                      const SizedBox(height: 8),
                      // qty + cart icon (compact) -> using QuantitySelector (which won't rebuild parent)
                      Row(
                        children: [
                          QuantitySelector(
                            initial: qty,
                            onChanged: (val) {
                              // hanya update local qty (tidak panggil setState agar tidak mereload parent)
                              qty = val;
                            },
                          ),
                          const SizedBox(width: 12),
                          // tombol keranjang UNGU yang harus diklik untuk memasukkan ke tas
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFF6B32D0),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: stock > 0
                                  ? () {
                                final parsedPrice = (price is num) ? price.toInt() : int.tryParse(price.toString()) ?? 0;
                                _addToCartDirectly(
                                  name: name.isEmpty ? 'Produk' : name,
                                  brand: brand,
                                  price: parsedPrice,
                                  imageUrl: imageForCart,
                                  qtyToAdd: qty,
                                  redirectToCart: true, // <-- redirect after add
                                );
                              }
                                  : null,
                              child: const Icon(Icons.add_shopping_cart, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ]),
                  ),
                ]),
              ),

              const SizedBox(height: 18),

              // store + visit button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  const CircleAvatar(radius: 20, backgroundColor: Colors.white, child: Icon(Icons.store, color: Colors.grey)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(storeName, style: const TextStyle(fontWeight: FontWeight.w700))),
                  ElevatedButton(
                    onPressed: () {
                      if (storeId.isNotEmpty) {
                        Navigator.pushNamed(context, '/owner-kunjungi-toko', arguments: {'storeId': storeId});
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Toko tidak tersedia.')));
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                    child: const Text("Kunjungi Toko"),
                  )
                ]),
              ),

              const SizedBox(height: 18),

              // variations small horizontal
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Variasi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  combos.isEmpty
                      ? const Text('-', style: TextStyle(color: Colors.black54))
                      : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(combos.length, (i) {
                        final c = combos[i];
                        return Padding(padding: const EdgeInsets.only(right: 10), child: _variationSmallTile(i, c));
                      }),
                    ),
                  ),
                ]),
              ),

              const SizedBox(height: 20),

              // description + collapsible (simple)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Deskripsi Produk', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Text(description.isEmpty ? '-' : description)),
                  if (_shouldShowSeeMore(description))
                    TextButton(onPressed: () {
                      showDialog(context: context, builder: (_) => AlertDialog(content: SingleChildScrollView(child: Text(description))));
                    }, child: const Text('+ Lihat Deskripsi Lengkap', style: TextStyle(color: Color(0xFF6B32D0)))),
                ]),
              ),

              const SizedBox(height: 20),

              // bahan & cara pakai (keputusan: they are inside white rounded container)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Divider(),
                  const Text('BAHAN :', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Text(material)),
                  if (_shouldShowSeeMore(material))
                    TextButton(onPressed: () {
                      showDialog(context: context, builder: (_) => AlertDialog(content: SingleChildScrollView(child: Text(material))));
                    }, child: const Text('+ Lihat Deskripsi Lengkap', style: TextStyle(color: Color(0xFF6B32D0)))),
                  const SizedBox(height: 12),
                  const Divider(),
                  const Text('CARA PENGGUNAAN :', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Text(howToUse)),
                  if (_shouldShowSeeMore(howToUse))
                    TextButton(onPressed: () {
                      showDialog(context: context, builder: (_) => AlertDialog(content: SingleChildScrollView(child: Text(howToUse))));
                    }, child: const Text('+ Lihat Deskripsi Lengkap', style: TextStyle(color: Color(0xFF6B32D0)))),
                  const SizedBox(height: 12),
                  const Divider(),
                ]),
              ),

              const SizedBox(height: 8),

              // Reviews section (no white bg for each review; simplified cardless design)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 8),
                  const Text('Ulasan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  if (reviewsList.isEmpty) ...[
                    const Text('Belum ada ulasan.', style: TextStyle(color: Colors.black54)),
                    const SizedBox(height: 12),
                  ] else ...[
                    Row(children: [
                      Row(children: List.generate(5, (i) {
                        final filled = i < avgRating.round();
                        return Icon(Icons.star, size: 16, color: filled ? Colors.amber : Colors.grey.shade300);
                      })),
                      const SizedBox(width: 8),
                      Text('${avgRating.toStringAsFixed(1)} • ${reviewsList.length} ulasan', style: const TextStyle(fontWeight: FontWeight.w600))
                    ]),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: reviewsList.map((r) {
                        final map = r is Map ? Map<String, dynamic>.from(r) : <String, dynamic>{};
                        final reviewer = (map['reviewerName'] ?? 'Anonim').toString();
                        final rating = map['rating'] ?? 0;
                        final message = (map['message'] ?? '').toString();
                        final createdAt = map['createdAt'];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Text(reviewer, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text(_formatTime(createdAt), style: const TextStyle(color: Colors.black54, fontSize: 12)),
                            ]),
                            const SizedBox(height: 6),
                            Row(children: List.generate(5, (i) => Icon(Icons.star, size: 14, color: i < (rating is num ? rating.toInt() : int.tryParse(rating.toString()) ?? 0) ? Colors.amber : Colors.grey.shade300))),
                            if (message.trim().isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(message),
                            ]
                          ]),
                        );
                      }).toList(),
                    )
                  ],
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          final currentUser = FirebaseAuth.instance.currentUser;
                          final initialName = currentUser?.displayName ?? currentUser?.email?.split('@').first;
                          _showAddReviewDialog(initialName: initialName);
                        },
                        style: OutlinedButton.styleFrom(backgroundColor: Colors.white, side: BorderSide(color: Colors.grey.shade300)),
                        child: const Text('Tambahkan Ulasan'),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                ]),
              ),

              const SizedBox(height: 40),
            ]),
          ),
        );
      },
    );
  }
}

/// Small self-contained quantity selector to avoid re-building parent stream
class QuantitySelector extends StatefulWidget {
  final int initial;
  final ValueChanged<int>? onChanged;
  const QuantitySelector({Key? key, this.initial = 1, this.onChanged}) : super(key: key);

  @override
  State<QuantitySelector> createState() => _QuantitySelectorState();
}

class _QuantitySelectorState extends State<QuantitySelector> {
  late int value;
  @override
  void initState() {
    super.initState();
    value = (widget.initial < 1) ? 1 : widget.initial;
  }

  void _set(int v) {
    if (v < 1) v = 1;
    setState(() {
      value = v;
    });
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: value > 1 ? () => _set(value - 1) : null,
            splashRadius: 18,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(value.toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _set(value + 1),
            splashRadius: 18,
          ),
        ],
      ),
    );
  }
}