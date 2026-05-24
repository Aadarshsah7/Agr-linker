import 'package:flutter/material.dart';
import '../data/mock_db.dart';

class CartItem {
  final Map<String, dynamic> product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
  double get subtotal => (product['pricePerKg'] as double) * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get count => _items.fold(0, (sum, i) => sum + i.quantity);
  double get total => _items.fold(0.0, (sum, i) => sum + i.subtotal);
  bool get isEmpty => _items.isEmpty;

  void addItem(Map<String, dynamic> product) {
    final existing = _items.firstWhere(
      (i) => i.product['id'] == product['id'],
      orElse: () => CartItem(product: {}, quantity: 0),
    );
    if (existing.quantity > 0) {
      existing.quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((i) => i.product['id'] == productId);
    notifyListeners();
  }

  void updateQty(String productId, int qty) {
    final item = _items.firstWhere((i) => i.product['id'] == productId);
    if (qty <= 0) {
      _items.remove(item);
    } else {
      item.quantity = qty;
    }
    notifyListeners();
  }

  Future<String> checkout(Map<String, dynamic> vendor) async {
    await Future.delayed(Duration(milliseconds: 600));
    final orderIds = <String>[];
    for (final item in _items) {
      final orderId =
          'ORD-${(MockDB.orders.length + 1).toString().padLeft(3, '0')}';
      orderIds.add(orderId);
      MockDB.orders.add({
        'id': orderId,
        'vendorId': vendor['id'],
        'vendorName': vendor['name'],
        'farmerId': item.product['farmerId'],
        'farmerName': item.product['farmer'],
        'productId': item.product['id'],
        'productName': item.product['name'],
        'qty': item.quantity.toDouble(),
        'total': item.subtotal,
        'hub': item.product['hub'],
        'province': item.product['province'],
        'status': 'Processing',
        'delivery': MockDB.getDeliveryTime(
          item.product['province'],
          vendor['province'],
        ),
        'date': DateTime.now().toIso8601String().substring(0, 10),
        'tracking': [
          {'step': 'Order Placed', 'done': true, 'time': '—'},
          {'step': 'Hub Received', 'done': false, 'time': '—'},
          {'step': 'Cold Storage', 'done': false, 'time': '—'},
          {'step': 'Out for Delivery', 'done': false, 'time': '—'},
          {'step': 'Delivered', 'done': false, 'time': '—'},
        ],
      });

      final currentStock = (item.product['stock'] as num?)?.toDouble() ?? 0;
      final remainingStock = currentStock - item.quantity;
      item.product['stock'] = remainingStock < 0 ? 0.0 : remainingStock;
      item.product['status'] = item.product['stock'] == 0
          ? 'Out of Stock'
          : item.product['stock'] <= 50
          ? 'Low Stock'
          : 'Available';
    }
    _items.clear();
    notifyListeners();
    return orderIds.join(', '); // return all order ids
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
