// lib/providers/product_firestore_provider.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product_model.dart';

class ProductFirestoreProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  bool isLoading = false;

  Future<String> uploadProductImage(File file) async {
    final fileName =
        "product_images/${DateTime.now().millisecondsSinceEpoch}.jpg";

    final ref = _storage.ref().child(fileName);
    final uploadTask = ref.putFile(file);

    final snapshot = await uploadTask.whenComplete(() {});
    final url = await snapshot.ref.getDownloadURL();
    return url;
  }

  Future<String> uploadVariationImage(File file) async {
    final fileName =
        "variation_images/${DateTime.now().millisecondsSinceEpoch}.jpg";

    final ref = _storage.ref().child(fileName);
    final uploadTask = ref.putFile(file);

    final snapshot = await uploadTask.whenComplete(() {});
    final url = await snapshot.ref.getDownloadURL();
    return url;
  }

  Future<bool> saveProduct(ProductModel model) async {
    try {
      isLoading = true;
      notifyListeners();

      final docRef = _db.collection("toko_products").doc();


      final Map<String, dynamic> raw = model.copyWith(id: docRef.id).toMap();

      if (raw['ownerId'] == null || (raw['ownerId'] as String).isEmpty) {
        debugPrint('saveProduct: WARNING ownerId kosong!');
        // Depending on policy: you may return false here; currently only warn.
      }

      raw['draft'] = (raw['draft'] is bool) ? raw['draft'] : false;
      raw['createdAt'] ??= FieldValue.serverTimestamp();
      raw['updatedAt'] = FieldValue.serverTimestamp();


      raw['ownerId'] ??= FirebaseAuth.instance.currentUser?.uid ?? '';
      raw['storeId'] ??= raw['ownerId'];

      await docRef.set(raw);

      isLoading = false;
      notifyListeners();
      debugPrint('saveProduct: success, id=${docRef.id}');
      return true;
    } catch (e, st) {
      debugPrint("🔥 ERROR SAVE PRODUCT: $e\n$st");
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel model) async {
  try {
    isLoading = true;
    notifyListeners();

    await _db.collection("toko_products").doc(model.id).update({
      // ❗ JANGAN SENTUH FIELD IDENTITAS
      // storeId, ownerId, createdAt tetap aman

      // ✏️ FIELD YANG BOLEH DIUBAH SAAT EDIT
      'name': model.name,
      'shortName': model.subName,
      'description': model.description,
      'category': model.category,
      'images': model.images,
      'combinations':
          model.combinations.map((e) => e.toMap()).toList(),
      'draft': model.draft,

      // META
      'updatedAt': FieldValue.serverTimestamp(),
    });

    isLoading = false;
    notifyListeners();
    debugPrint('updateProduct: success, id=${model.id}');
    return true;
  } catch (e, st) {
    debugPrint("🔥 ERROR UPDATE PRODUCT: $e\n$st");
    isLoading = false;
    notifyListeners();
    return false;
  }
}


  Future<bool> deleteProduct(String id) async {
    try {
      await _db.collection("toko_products").doc(id).delete();
      debugPrint('deleteProduct: deleted $id');
      return true;
    } catch (e) {
      debugPrint("🔥 ERROR DELETE PRODUCT: $e");
      return false;
    }
  }

  Stream<List<ProductModel>> getAllProducts() {
    return _db
        .collection("toko_products")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => ProductModel.fromDoc(doc)).toList(),
        );
  }

  Stream<List<ProductModel>> getProductsByStore(String storeId) {
    return _db
        .collection('toko_products')
        .where('storeId', isEqualTo: storeId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ProductModel.fromDoc(d)).toList());
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final doc = await _db.collection("toko_products").doc(id).get();
      if (!doc.exists) return null;
      return ProductModel.fromDoc(doc);
    } catch (e) {
      debugPrint("🔥 ERROR GET PRODUCT BY ID: $e");
      return null;
    }
  }
}
