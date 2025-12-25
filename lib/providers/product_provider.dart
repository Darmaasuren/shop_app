import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> products = [];

  Future<void> loadProducts() async {
    products = await ApiService().fetchProducts();
    notifyListeners();
  }
}
