// lib/screens/owner/penjualan/order_detail_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/store_profile_provider.dart';
import '../../../providers/order_provider.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  String _formatCurrency(double v) {
    final intVal = v.toInt();
    final s = intVal.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      buffer.write(s[i]);
      count++;
      if (count == 3 && i != 0) {
        buffer.write('.');
        count = 0;
      }
    }
    return 'Rp ' + buffer.toString().split('').reversed.join();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProfileProvider>();
    final orderProvider = context.read<OrderProvider>();
    final docStream = orderProvider.orderStream(orderId);

    return Scaffold(
      backgroundColor: const Color(0xFFF4EDFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4EDFF),
        elevation: 0,
        title: const Text('Detail Pesanan', style: TextStyle(color: Colors.black87)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.pop(context)),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: docStream,
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData || !snap.data!.exists) return const Center(child: Text('Order tidak ditemukan'));
          final data = snap.data!.data()!;
          final items = (data['items'] as List?) ?? [];
          final subtotal = (data['subtotal'] as num?)?.toDouble() ?? 0.0;
          final status = data['status'] as String? ?? 'unknown';
          final note = data['note'] as String? ?? '';
          final address = data['address'] as String? ?? '';
          final customerName = data['customerName'] as String? ?? 'Customer';

          return Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(store.name.isEmpty ? 'Detail Pesanan' : store.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Order No: $orderId', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(children: [
                    const CircleAvatar(radius: 24, child: Icon(Icons.person)),
                    const SizedBox(width: 10),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(customerName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(address, style: const TextStyle(color: Colors.black54)),
                    ]),
                    const Spacer(),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Colors.green.shade600), child: Text(status, style: const TextStyle(color: Colors.white))),
                  ]),
                ]),
              ),
              const SizedBox(height: 12),
              const Text('Items', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                child: Column(
                  children: items.map<Widget>((rawItem) {
                    final item = Map<String, dynamic>.from(rawItem as Map);
                    final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                    final qty = (item['qty'] as num?)?.toInt() ?? 0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.image_not_supported)),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item['title'] as String? ?? '-', style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text('x$qty', style: const TextStyle(color: Colors.black54))])),
                        Text(_formatCurrency(price), style: const TextStyle(fontWeight: FontWeight.w700)),
                      ]),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal', style: TextStyle(color: Colors.black54)), Text(_formatCurrency(subtotal), style: const TextStyle(fontWeight: FontWeight.w700))]),
              const SizedBox(height: 12),
              if (note.isNotEmpty) ...[const Text('Catatan Pembeli', style: TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 6), Text(note), const SizedBox(height: 12)],
              const Spacer(),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () {
                  showModalBottomSheet(context: context, builder: (_) => Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Atur Pesanan', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    ListTile(title: const Text('Tolak / Batalkan'), onTap: () async {
                      Navigator.pop(context);
                      await orderProvider.updateOrderStatus(orderId, 'canceled');
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pesanan dibatalkan')));
                    }),
                    ListTile(title: const Text('Ubah status ke: Dikirim'), onTap: () async {
                      Navigator.pop(context);
                      await orderProvider.updateOrderStatus(orderId, 'shipped');
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status diubah menjadi Dikirim')));
                    }),
                  ],),));
                }, child: const Text('Atur Pesanan'))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(onPressed: () async {
                  await FirebaseFirestore.instance.collection('orders').doc(orderId).set({'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perubahan disimpan')));
                }, style: ElevatedButton.styleFrom(backgroundColor: Colors.black), child: const Text('Simpan'))),
              ]),
            ]),
          );
        },
      ),
    );
  }
}