import 'package:flutter_test/flutter_test.dart';
import 'package:freshlink_nepal/data/mock_db.dart';
import 'package:freshlink_nepal/providers/auth_provider.dart';
import 'package:freshlink_nepal/providers/cart_provider.dart';
import 'package:freshlink_nepal/providers/product_provider.dart';

void main() {
  late List<Map<String, dynamic>> usersSnapshot;
  late List<Map<String, dynamic>> productsSnapshot;
  late List<Map<String, dynamic>> ordersSnapshot;

  setUp(() {
    usersSnapshot = MockDB.users
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    productsSnapshot = MockDB.products
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    ordersSnapshot = MockDB.orders
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  });

  tearDown(() {
    MockDB.users = usersSnapshot;
    MockDB.products = productsSnapshot;
    MockDB.orders = ordersSnapshot;
  });

  test(
    'auth provider logs in demo roles and rejects bad credentials',
    () async {
      final auth = AuthProvider();

      expect(await auth.login('', ''), isNotNull);
      expect(await auth.login('9841000001', 'farmer123'), isNull);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.role, 'farmer');

      auth.logout();
      expect(await auth.login('9841000001', 'wrong-password'), isNotNull);
      expect(auth.isLoggedIn, isFalse);
    },
  );

  test('product provider supports add, update, and delete listing flow', () {
    final products = ProductProvider();
    final product = {
      'id': 'test-product',
      'name': 'Test Beans',
      'emoji': '🌱',
      'category': 'Vegetables',
      'province': 'Bagmati',
      'district': 'Kathmandu',
      'farmer': 'Test Farmer',
      'farmerId': 'f1',
      'hub': 'Kathmandu Hub',
      'pricePerKg': 80.0,
      'stock': 20.0,
      'unit': 'kg',
      'grade': 'A',
      'freshness': '1 day',
      'delivery': {'Bagmati': '6–8 hrs', 'Madhesh': '10–12 hrs'},
      'status': 'Low Stock',
      'listed': '2026-05-11',
      'description': 'Test listing',
    };

    products.addProduct(product);
    expect(products.products.any((p) => p['id'] == 'test-product'), isTrue);

    products.updateProduct({...product, 'stock': 60.0, 'status': 'Available'});
    expect(
      products.products.firstWhere((p) => p['id'] == 'test-product')['stock'],
      60.0,
    );

    products.deleteProduct('test-product');
    expect(products.products.any((p) => p['id'] == 'test-product'), isFalse);
  });

  test('cart checkout creates orders and reduces product stock', () async {
    final cart = CartProvider();
    final vendor = MockDB.users.firstWhere((u) => u['role'] == 'vendor');
    final product = MockDB.products.first;
    final startingOrders = MockDB.orders.length;
    final startingStock = (product['stock'] as num).toDouble();

    cart.addItem(product);
    cart.addItem(product);
    final orderIds = await cart.checkout(vendor);

    expect(orderIds, contains('ORD-'));
    expect(cart.isEmpty, isTrue);
    expect(MockDB.orders.length, startingOrders + 1);
    expect(product['stock'], startingStock - 2);
  });
}
