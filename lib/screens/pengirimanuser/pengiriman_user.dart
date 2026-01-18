import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PengirimanUserScreen extends StatelessWidget {
  /// status: 'dikemas' | 'dikirim' | 'selesai'
  final String status;
  const PengirimanUserScreen({Key? key, required this.status}) : super(key: key);

  // Helper: convert various createdAt formats to DateTime (safe)
  static DateTime _toDate(dynamic ts) {
    try {
      if (ts == null) return DateTime.fromMillisecondsSinceEpoch(0);
      if (ts is Timestamp) return ts.toDate().toLocal();
      if (ts is DateTime) return ts.toLocal();
      if (ts is int) {
        // decide seconds vs millis: if > 10^12 treat as millis
        if (ts > 1000000000000) return DateTime.fromMillisecondsSinceEpoch(ts).toLocal();
        return DateTime.fromMillisecondsSinceEpoch(ts * 1000).toLocal();
      }
      if (ts is String) {
        return DateTime.parse(ts).toLocal();
      }
    } catch (_) {}
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  // Stream of sorted maps (client-side sorting)
  Stream<List<Map<String, dynamic>>> _streamSortedOrders() {
    final col = FirebaseFirestore.instance.collection('orders');
    // equality where() doesn't require composite index
    return col.where('status', isEqualTo: status).snapshots().map((snap) {
      final list = snap.docs.map((d) {
        final m = Map<String, dynamic>.from(d.data());
        m['_id'] = d.id;
        return m;
      }).toList();

      // sort descending by createdAt (newest first)
      list.sort((a, b) {
        final da = _toDate(a['createdAt']);
        final db = _toDate(b['createdAt']);
        return db.compareTo(da);
      });
      return list;
    });
  }

  String _rp(dynamic v) {
    try {
      final n = (v is num) ? v.toInt() : int.tryParse(v.toString()) ?? 0;
      final s = n.toString();
      final sb = StringBuffer();
      for (var i = 0; i < s.length; i++) {
        final pos = s.length - i;
        sb.write(s[i]);
        if (pos > 1 && pos % 3 == 1) sb.write('.');
      }
      return 'Rp ${sb.toString()}';
    } catch (_) {
      return 'Rp 0';
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = 'Pesanan - ${status[0].toUpperCase()}${status.substring(1)}';
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF6B32D0),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _streamSortedOrders(),
        builder: (context, snap) {
          if (snap.hasError) {
            // show helpful message (if composite-index error appeared previously)
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Text(
                  'Terjadi kesalahan: ${snap.error}\n\nJika pesan menyebut "requires an index", buat composite index di Firebase Console untuk kombinasi field yang diminta, atau kontak dev.',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snap.data ?? [];
          if (items.isEmpty) {
            return Center(child: Text('Belum ada pesanan dengan status "$status".', style: const TextStyle(color: Colors.black54)));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, idx) {
              final doc = items[idx];
              final storeName = (doc['storeName'] ?? doc['shopName'] ?? 'Toko').toString();
              final createdAt = _toDate(doc['createdAt']);
              final itemsArr = (doc['items'] is List) ? List<Map<String, dynamic>>.from(doc['items'].map((e) => e is Map ? Map<String,dynamic>.from(e) : <String,dynamic>{})) : <Map<String,dynamic>>[];
              final firstItem = itemsArr.isNotEmpty ? itemsArr.first : null;
              final firstImage = (firstItem != null) ? (firstItem['image'] ?? firstItem['imageUrl']) : null;
              final firstName = (firstItem != null) ? (firstItem['name'] ?? '') : '';
              final qtyText = itemsArr.isNotEmpty ? 'x${itemsArr.fold<int>(0, (s, it) => s + ((it['qty'] is int) ? it['qty'] as int : int.tryParse(it['qty']?.toString() ?? '1') ?? 1))}' : '';
              final totalRaw = doc['total'] ?? doc['grandTotal'] ?? 0;

              return Material(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFF3E9FF),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      // image
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: (firstImage != null && firstImage.toString().isNotEmpty)
                            ? Image.network(firstImage.toString(), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image))
                            : const Icon(Icons.image, size: 36, color: Colors.grey),
                      ),

                      const SizedBox(width: 12),
                      // details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(storeName, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            if (firstName.isNotEmpty) ...[
                              Text(firstName, maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                            ],
                            Text('Tanggal: ${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour.toString().padLeft(2,'0')}:${createdAt.minute.toString().padLeft(2,'0')}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                          ],
                        ),
                      ),

                      // price / qty
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(qtyText, style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Text(_rp(totalRaw), style: const TextStyle(fontWeight: FontWeight.w900)),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              // contoh: buka detail order (kamu bisa implement lebih lanjut)
                              final id = doc['_id']?.toString() ?? '';
                              if (id.isNotEmpty) {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailExampleScreen(orderId: id)));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ID order tidak tersedia')));
                              }
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6B32D0)),
                            child: const Text('Lihat', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// contoh placeholder screen detail order — ganti dengan implementasimu sendiri
class OrderDetailExampleScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailExampleScreen({Key? key, required this.orderId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: Center(child: Text('Detail order id: $orderId')),
    );
  }
}