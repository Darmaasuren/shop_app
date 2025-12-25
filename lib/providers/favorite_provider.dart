import 'package:flutter/material.dart';
import '../models/product.dart';

class FavoritesProvider with ChangeNotifier {
  final List<Product> _favorites = [];

  List<Product> get favorites => _favorites;

  void toggleFavorite(Product product) {
    // Title-аар давхардлыг шалгах
    final existing = _favorites.indexWhere((p) => p.title == product.title);
    if (existing != -1) {
      _favorites.removeAt(existing);
    } else {
      _favorites.add(product);
    }
    notifyListeners();
  }

  bool isFavorite(Product product) {
    return _favorites.any((p) => p.title == product.title);
  }
}
