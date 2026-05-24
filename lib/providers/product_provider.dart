import 'package:flutter/material.dart';
import '../data/mock_db.dart';

class ProductProvider extends ChangeNotifier {
  List<Map<String, dynamic>> get products => MockDB.products;

  void addProduct(Map<String, dynamic> product) {
    MockDB.products.add(product);
    notifyListeners();
  }

  void updateProduct(Map<String, dynamic> product) {
    final index = MockDB.products.indexWhere((p) => p['id'] == product['id']);
    if (index != -1) {
      MockDB.products[index] = product;
      notifyListeners();
    }
  }

  void deleteProduct(String id) {
    MockDB.products.removeWhere((p) => p['id'] == id);
    notifyListeners();
  }
}
