// lib/services/cart_service.dart
import 'package:flutter/foundation.dart';

class CartItem {
  final String name;
  final String brand;
  final int price;            // rupiah
  final String? imageUrl;
  int qty;

  CartItem({
    required this.name,
    required this.brand,
    required this.price,
    this.imageUrl,
    this.qty = 1,
  });
}

class CartService extends ChangeNotifier {
  CartService._();
  static final CartService instance = CartService._();

  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);

  // Total jumlah item (di-badge): jumlah qty, bukan jumlah baris
  int get itemCount => _items.fold(0, (s, it) => s + it.qty);

  int get grandTotal => _items.fold(0, (s, it) => s + it.price * it.qty);

  void add(CartItem item) {
    final i = _items.indexWhere((e) => e.name == item.name && e.brand == item.brand);
    if (i >= 0) {
      _items[i].qty += item.qty;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void inc(int index) {
    _items[index].qty++;
    notifyListeners();
  }

  void dec(int index) {
    if (_items[index].qty > 1) {
      _items[index].qty--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  void removeAt(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}