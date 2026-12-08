import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/api_config.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/cartcontroller.dart';
import 'package:flutter_application_1/controllers/homecontroller.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:flutter_application_1/widgets/food_image.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  final CartController cart = Get.find<CartController>();

  static const _paymentOptions = ['Cash on Delivery', 'M-Pesa on Delivery'];
  String _payment = _paymentOptions.first;
  bool _placing = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _money(double v) => 'Ksh ${v.toStringAsFixed(2)}';

  void _error(String msg) {
    Get.snackbar(
      'Order failed',
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
      duration: const Duration(seconds: 5),
    );
  }

  Future<void> _placeOrder() async {
    if (cart.items.isEmpty) {
      _error('Your cart is empty.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _placing = true);
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.url('place_order.php')),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': Get.find<Logincontroller>().readUserId(),
              'customer_name': _name.text.trim(),
              'phone': _phone.text.trim(),
              'address': _address.text.trim(),
              'notes': _notes.text.trim(),
              'payment_method': _payment,
              'items': cart.items
                  .map((i) => {'id': i.id, 'quantity': i.quantity})
                  .toList(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        final orderId = data['order_id'];
        final total = double.tryParse(data['total'].toString()) ?? cart.total;
        cart.clear();
        await Get.dialog(
          AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Column(
              children: [
                Icon(Icons.check_circle, color: AppColors.success, size: 56),
                SizedBox(height: 10),
                Text('Order placed!', textAlign: TextAlign.center),
              ],
            ),
            content: Text(
              'Order #$orderId  •  ${_money(total)}\n\n'
              'We are preparing your food and will deliver it to:\n'
              '${_address.text.trim()}',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text(
                  'OK',
                  style: TextStyle(color: AppColors.secondary),
                ),
              ),
            ],
          ),
          barrierDismissible: false,
        );
        Get.find<Homecontroller>().switchTab(2); // Orders tab
        Get.back(); // leave checkout
      } else {
        _error(data['message']?.toString() ?? 'Something went wrong.');
      }
    } on FormatException {
      _error(
        'The server did not return valid JSON. Open '
        '${ApiConfig.url('place_order.php')} in a browser and check the PHP error '
        '(did you run setup_orders.sql?).',
      );
    } catch (e) {
      _error('Could not reach the server: $e');
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Obx(() {
        if (cart.items.isEmpty) return _emptyCart();
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _sectionTitle('Your Order'),
                  ...cart.items.map(_orderRow),
                  const SizedBox(height: 20),
                  _sectionTitle('Delivery Details'),
                  _deliveryForm(),
                  const SizedBox(height: 20),
                  _sectionTitle('Payment'),
                  ..._paymentOptions.map(_paymentTile),
                  const SizedBox(height: 20),
                  _sectionTitle('Summary'),
                  _summary(),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            _placeOrderBar(),
          ],
        );
      }),
    );
  }

  Widget _emptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: AppColors.accent,
            ),
            const SizedBox(height: 16),
            const Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add something tasty from the menu.',
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.find<Homecontroller>().switchTab(1);
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
              ),
              child: const Text(
                'Browse Menu',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      t,
      style: const TextStyle(
        color: AppColors.primary,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _orderRow(CartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          FoodImage(
            url: item.imageUrl,
            height: 64,
            width: 64,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _money(item.lineTotal),
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _qtyButton(Icons.remove, () => cart.decrement(item)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '${item.quantity}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ),
          _qtyButton(Icons.add, () => cart.increment(item)),
        ],
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: AppColors.primary),
    ),
  );

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: AppColors.secondary),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.secondary, width: 1.5),
    ),
  );

  Widget _deliveryForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: _dec('Full name', Icons.person_outline),
            validator: (v) =>
                (v == null || v.trim().length < 2) ? 'Enter your name' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: _dec('Phone number', Icons.phone_outlined),
            validator: (v) {
              final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
              return digits.length < 9 ? 'Enter a valid phone number' : null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _address,
            maxLines: 2,
            decoration: _dec(
              'Delivery address (area, street, building)',
              Icons.location_on_outlined,
            ),
            validator: (v) => (v == null || v.trim().length < 5)
                ? 'Enter your delivery address'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notes,
            maxLines: 2,
            decoration: _dec(
              'Notes for the rider (optional)',
              Icons.edit_note,
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentTile(String option) {
    final selected = _payment == option;
    return GestureDetector(
      onTap: () => setState(() => _payment = option),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.secondary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.secondary : AppColors.textGrey,
            ),
            const SizedBox(width: 10),
            Text(
              option,
              style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary() {
    Widget row(String l, String v, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l,
            style: TextStyle(
              color: bold ? AppColors.primary : AppColors.textGrey,
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            v,
            style: TextStyle(
              color: bold ? AppColors.secondary : AppColors.textDark,
              fontSize: bold ? 18 : 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          row('Subtotal (${cart.count} items)', _money(cart.subtotal)),
          row('Delivery fee', _money(cart.delivery)),
          const Divider(height: 20),
          row('Total', _money(cart.total), bold: true),
        ],
      ),
    );
  }

  Widget _placeOrderBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _placing ? null : _placeOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              disabledBackgroundColor: AppColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _placing
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Place Order  •  ${_money(cart.total)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
