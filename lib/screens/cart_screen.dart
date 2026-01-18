// lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import '../services/cart_service.dart';
//import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String _rp(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final k = s.length - i;
      b.write(s[i]);
      if (k > 1 && k % 3 == 1) b.write('.');
    }
    return 'Rp $b';
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF2ECFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD7CBFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Tas Belanja', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
      ),
      body: AnimatedBuilder(
        animation: cart,
        builder: (_, __) {
          if (cart.items.isEmpty) {
            return const Center(child: Text('Tas masih kosong'));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemCount: cart.items.length,
                  itemBuilder: (_, i) {
                    final it = cart.items[i];
                    final total = it.price * it.qty;
                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7DBFF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: it.imageUrl == null
                              ? const Icon(Icons.image, size: 24)
                              : Image.network(it.imageUrl!, fit: BoxFit.contain),
                        ),
                        title: Text(it.brand, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(it.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                            Text(_rp(it.price), style: const TextStyle(color: Colors.black54)),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => cart.dec(i),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text('${it.qty}', style: const TextStyle(fontWeight: FontWeight.w800)),
                                IconButton(
                                  onPressed: () => cart.inc(i),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () => cart.removeAt(i),
                              child: const Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Text('Hapus', style: TextStyle(color: Colors.red)),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(_rp(total), style: const TextStyle(fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                decoration: const BoxDecoration(color: Colors.white),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.w900))),
                        Text(_rp(cart.grandTotal), style: const TextStyle(fontWeight: FontWeight.w900)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: cart.items.isEmpty
                            ? null
                            : () => Navigator.pushNamed(context, '/checkout'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB79AF9),
                          disabledBackgroundColor: const Color(0xFFB79AF9).withOpacity(.4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('LANJUT CHECKOUT',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}