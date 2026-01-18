// lib/providers/order_provider.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class OrderProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<QueryDocumentSnapshot<Map<String, dynamic>>> orders = [];
  QueryDocumentSnapshot<Map<String, dynamic>>? _lastDoc;
  bool hasMore = true;
  bool loading = false;
  static const int pageSize = 10;

  /// Reset state and load first page
  Future<void> reset(String storeId) async {
    orders = [];
    _lastDoc = null;
    hasMore = true;
    loading = false;
    notifyListeners();
    await fetchMore(storeId);
  }

  /// Fetch next page
  Future<void> fetchMore(String storeId) async {
    if (!hasMore || loading) return;
    loading = true;
    notifyListeners();

    try {
      // build query
      Query<Map<String, dynamic>> q = _db
          .collection('orders')
          .where('storeId', isEqualTo: storeId)
          .orderBy('createdAt', descending: true)
          .limit(pageSize);

      if (_lastDoc != null) q = q.startAfterDocument(_lastDoc!);

      if (kDebugMode) {
        print('OrderProvider.fetchMore -> querying orders for storeId="$storeId" '
            '${_lastDoc != null ? "(startAfter lastDoc)" : "(firstPage)"}');
      }

      final snap = await q.get();

      if (kDebugMode) {
        print('OrderProvider.fetchMore -> got ${snap.docs.length} docs from filtered query');
      }

      if (snap.docs.isEmpty) {
        // debug fallback: coba hapus filter storeId sekali (hanya untuk debugging)
        if (kDebugMode) {
          try {
            final snap2 = await _db
                .collection('orders')
                .orderBy('createdAt', descending: true)
                .limit(5)
                .get();
            print('OrderProvider.fetchMore -> fallback (no store filter) got ${snap2.docs.length} docs. '
                'This means orders exist but storeId filter returned none. Check the "storeId" values in your orders docs.');
          } catch (e) {
            print('OrderProvider.fetchMore -> fallback query error: $e');
          }
        }

        // mark no more results for this query
        hasMore = false;
      } else {
        orders.addAll(snap.docs);
        _lastDoc = snap.docs.last;
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('OrderProvider.fetchMore error: $e');
        print(st);
        // Firestore sometimes returns an index-required error that includes a URL.
        // Watch the console for hints about missing composite index if needed.
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> orderStream(String orderId) {
    return _db.collection('orders').doc(orderId).snapshots();
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _db.collection('orders').doc(orderId).set({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp()
    }, SetOptions(merge: true));
  }
}