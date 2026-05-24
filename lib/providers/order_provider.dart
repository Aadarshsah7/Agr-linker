import 'package:flutter/material.dart';
import '../data/mock_db.dart';

class OrderProvider extends ChangeNotifier {
  List<Map<String, dynamic>> get orders => MockDB.orders;

  void updateOrderStatus(String id, String status) {
    final index = MockDB.orders.indexWhere((o) => o['id'] == id);
    if (index != -1) {
      MockDB.orders[index]['status'] = status;
      notifyListeners();
    }
  }
}
