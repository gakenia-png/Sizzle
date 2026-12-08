import 'package:get/get.dart';

class CartItem {
  final int id;
  final String name;
  final double price;
  final String imageUrl;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.quantity = 1,
  });

  double get lineTotal => price * quantity;
}

class CartController extends GetxController {
  /// Keep in sync with $deliveryFee in place_order.php.
  static const double deliveryFee = 150.0;

  final items = <CartItem>[].obs;

  int get count => items.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => items.fold(0.0, (sum, i) => sum + i.lineTotal);
  double get delivery => items.isEmpty ? 0 : deliveryFee;
  double get total => subtotal + delivery;

  void add(Map<String, dynamic> menuItem) {
    final id = menuItem['id'] as int;
    final existing = items.firstWhereOrNull((i) => i.id == id);
    if (existing != null) {
      existing.quantity++;
      items.refresh();
    } else {
      items.add(CartItem(
        id: id,
        name: menuItem['name'],
        price: (menuItem['price'] as num).toDouble(),
        imageUrl: menuItem['image_url'] ?? '',
      ));
    }
  }

  void increment(CartItem item) {
    item.quantity++;
    items.refresh();
  }

  void decrement(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
      items.refresh();
    } else {
      items.remove(item);
    }
  }

  void remove(CartItem item) => items.remove(item);
  void clear() => items.clear();
}
