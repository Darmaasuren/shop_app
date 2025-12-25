// cart_provider.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  String userId;
  final Map<Product, int> _items = {};
  bool isLoading = true; // load хийгдэж байгаа эсэх

  CartProvider({required this.userId}) {
    _loadCart();
  }

  Map<Product, int> get items => _items;
  double get totalPrice =>
      _items.entries.fold(0, (sum, e) => sum + e.key.price * e.value);
  int get totalItems => _items.values.fold(0, (sum, qty) => sum + qty);

  // Firestore-с load хийх
  Future<void> _loadCart() async {
    isLoading = true;
    notifyListeners();

    final cartSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();

    _items.clear();
    for (var doc in cartSnap.docs) {
      final data = doc.data();
      final product = Product(
        id: int.parse(doc.id),
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        price: (data['price'] as num).toDouble(),
        image: data['image'] ?? '',
      );
      _items[product] = data['quantity'] ?? 1;
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> addToCart(Product product) async {
    // Ижил бараа байгаа эсэхийг шалгах
    final existing = _items.keys.firstWhere(
      (p) => p.id == product.id,
      orElse: () =>
          Product(id: -1, title: '', description: '', price: 0, image: ''),
    );

    if (existing.id != -1) {
      _items[existing] = _items[existing]! + 1;
    } else {
      _items[product] = 1;
    }

    notifyListeners();

    final cartRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(product.id.toString());

    // Firestore-д quantity update хийх
    await cartRef.set({
      'title': product.title,
      'description': product.description,
      'price': product.price,
      'image': product.image,
      'quantity': _items[product],
    });
  }

  Future<void> decreaseQuantity(Product product) async {
    final existing = _items.keys.firstWhere(
      (p) => p.id == product.id,
      orElse: () =>
          Product(id: -1, title: '', description: '', price: 0, image: ''),
    );

    if (existing.id != -1) {
      if (_items[existing]! > 1) {
        _items[existing] = _items[existing]! - 1;
      } else {
        _items.remove(existing);
      }
      notifyListeners();

      final cartRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(product.id.toString());

      if (_items.containsKey(product)) {
        await cartRef.update({'quantity': _items[product]});
      } else {
        await cartRef.delete();
      }
    }
  }

  Future<void> clearCart() async {
    _items.clear();
    notifyListeners();

    final cartSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();

    for (var doc in cartSnap.docs) {
      await doc.reference.delete();
    }
  }
}
