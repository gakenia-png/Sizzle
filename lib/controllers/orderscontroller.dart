import 'dart:convert';

import 'package:flutter_application_1/configs/api_config.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class OrderItem {
  final int id;
  final String name;
  final double price;
  final int quantity;
  final String imageUrl;

  OrderItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    id: int.tryParse(j['id'].toString()) ?? 0,
    name: (j['name'] ?? 'Item').toString(),
    price: double.tryParse(j['price'].toString()) ?? 0,
    quantity: int.tryParse(j['quantity'].toString()) ?? 1,
    imageUrl: ApiConfig.imageUrl(j['image_url']?.toString()),
  );
}

class OrderModel {
  final int id;
  final String rawStatus;
  final double total;
  final double deliveryFee;
  final DateTime? createdAt;
  final String address;
  final String phone;
  final String customerName;
  final String paymentMethod;
  final List<OrderItem> items;

  OrderModel({
    required this.id,
    required this.rawStatus,
    required this.total,
    required this.deliveryFee,
    required this.createdAt,
    required this.address,
    required this.phone,
    required this.customerName,
    required this.paymentMethod,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
    id: int.tryParse(j['id'].toString()) ?? 0,
    rawStatus: (j['status'] ?? 'pending').toString(),
    total: double.tryParse(j['total'].toString()) ?? 0,
    deliveryFee: double.tryParse(j['delivery_fee'].toString()) ?? 0,
    createdAt: DateTime.tryParse(
      (j['created_at'] ?? '').toString().replaceFirst(' ', 'T'),
    ),
    address: (j['address'] ?? '').toString(),
    phone: (j['phone'] ?? '').toString(),
    customerName: (j['customer_name'] ?? '').toString(),
    paymentMethod: (j['payment_method'] ?? '').toString(),
    items: (j['items'] as List? ?? [])
        .map((i) => OrderItem.fromJson(Map<String, dynamic>.from(i)))
        .toList(),
  );

  String get status => rawStatus.toLowerCase().trim().replaceAll(' ', '_');

  /// Orders that are still being prepared / delivered.
  bool get isActive => !const [
    'delivered',
    'completed',
    'cancelled',
    'canceled',
    'rejected',
  ].contains(status);

  bool get isCancelled => status == 'cancelled' || status == 'canceled';

  String get statusLabel {
    if (status.isEmpty) return 'Pending';
    final words = status.split('_');
    return words
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  int get itemCount => items.fold(0, (s, i) => s + i.quantity);

  String get itemsSummary => items.isEmpty
      ? 'Order #$id'
      : items.map((i) => '${i.quantity}× ${i.name}').join(', ');

  String get firstImage => items.isEmpty ? '' : items.first.imageUrl;

  String get dateLabel {
    final d = createdAt;
    if (d == null) return '';
    final now = DateTime.now();
    final days = DateTime(now.year, now.month, now.day)
        .difference(DateTime(d.year, d.month, d.day))
        .inDays;
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final t = '$h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
    if (days == 0) return 'Today, $t';
    if (days == 1) return 'Yesterday, $t';
    const mon = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${mon[d.month - 1]}, $t';
  }
}

class OrdersController extends GetxController {
  final orders = <OrderModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  List<OrderModel> get active => orders.where((o) => o.isActive).toList();
  List<OrderModel> get history => orders.where((o) => !o.isActive).toList();
  double get totalSpent =>
      orders.where((o) => !o.isCancelled).fold(0.0, (s, o) => s + o.total);

  Future<void> fetch() async {
    final uid = Get.find<Logincontroller>().readUserId();
    if (uid <= 0) {
      orders.clear();
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await http
          .get(Uri.parse(ApiConfig.url('get_orders.php?user_id=$uid')))
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(res.body);
      if (body['success'] == 1) {
        orders.value = (body['data'] as List)
            .map((o) => OrderModel.fromJson(Map<String, dynamic>.from(o)))
            .toList();
      } else {
        errorMessage.value = body['message']?.toString() ?? 'Could not load orders';
      }
    } on FormatException {
      errorMessage.value =
          'Server did not return valid JSON. Open ${ApiConfig.url('get_orders.php?user_id=$uid')} in a browser to see the error.';
    } catch (e) {
      errorMessage.value = 'Could not reach the server: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void clear() {
    orders.clear();
    errorMessage.value = '';
  }
}
