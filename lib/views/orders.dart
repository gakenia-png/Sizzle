import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/cartcontroller.dart';
import 'package:flutter_application_1/controllers/orderscontroller.dart';
import 'package:flutter_application_1/widgets/food_image.dart';
import 'package:get/get.dart';

class Orders extends StatelessWidget {
  const Orders({super.key});

  @override
  Widget build(BuildContext context) {
    final oc = Get.find<OrdersController>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: const Text(
            'My Orders',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: AppColors.secondary,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Current'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: Obx(() {
          if (oc.isLoading.value && oc.orders.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            );
          }
          if (oc.errorMessage.value.isNotEmpty && oc.orders.isEmpty) {
            return _errorState(oc);
          }
          return TabBarView(
            children: [
              _list(oc, oc.active, isActive: true),
              _list(oc, oc.history, isActive: false),
            ],
          );
        }),
      ),
    );
  }

  Widget _list(
    OrdersController oc,
    List<OrderModel> orders, {
    required bool isActive,
  }) {
    return RefreshIndicator(
      color: AppColors.secondary,
      onRefresh: oc.fetch,
      child: orders.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [SizedBox(height: 420, child: _emptyState(isActive))],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, i) =>
                  _OrderCard(order: orders[i], isActive: isActive),
            ),
    );
  }

  Widget _errorState(OrdersController oc) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              oc.errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: oc.fetch,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(bool isActive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: 80,
            color: AppColors.secondary.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            isActive ? 'No current orders' : 'No past orders yet',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isActive
                ? 'Orders you place will show up here'
                : 'Delivered orders will appear here',
            style: const TextStyle(color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

Color _statusColor(OrderModel o) {
  switch (o.status) {
    case 'delivered':
    case 'completed':
      return AppColors.success;
    case 'cancelled':
    case 'canceled':
    case 'rejected':
      return AppColors.primary;
    case 'pending':
    case 'confirmed':
    case 'preparing':
      return AppColors.warning;
    default:
      return AppColors.secondary;
  }
}

String _money(double v) => 'Ksh ${v.toStringAsFixed(2)}';

void _reorder(OrderModel order) {
  final cart = Get.find<CartController>();
  for (final item in order.items) {
    if (item.id == 0) continue;
    for (var i = 0; i < item.quantity; i++) {
      cart.add({
        'id': item.id,
        'name': item.name,
        'price': item.price,
        'image_url': item.imageUrl,
      });
    }
  }
  Get.toNamed('/checkout');
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool isActive;
  const _OrderCard({required this.order, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order);

    return GestureDetector(
      onTap: () => _showDetails(context, order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                FoodImage(
                  url: order.firstImage,
                  height: 60,
                  width: 60,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.itemsSummary,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 13,
                            color: AppColors.textGrey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            order.dateLabel,
                            style: const TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'}',
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 13,
                  ),
                ),
                Text(
                  _money(order.total),
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showDetails(context, order),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.secondary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isActive ? 'Track Order' : 'View Details',
                      style: const TextStyle(color: AppColors.secondary),
                    ),
                  ),
                ),
                if (order.items.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _reorder(order),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isActive ? 'Reorder' : 'Order Again',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _steps = [
  ['pending', 'Order placed'],
  ['confirmed', 'Confirmed'],
  ['preparing', 'Preparing'],
  ['ready', 'Ready / on the way'],
  ['delivered', 'Delivered'],
];

void _showDetails(BuildContext context, OrderModel o) {
  final current = _steps.indexWhere((s) => s[0] == o.status);
  final reached = o.status == 'out_for_delivery'
      ? 3
      : (current < 0 ? 0 : current);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #${o.id}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                o.statusLabel,
                style: TextStyle(
                  color: _statusColor(o),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            o.dateLabel,
            style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
          ),
          if (o.isActive) ...[
            const SizedBox(height: 18),
            ...List.generate(_steps.length, (i) {
              final done = i <= reached;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: done ? AppColors.secondary : AppColors.border,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _steps[i][1],
                      style: TextStyle(
                        color: done ? AppColors.textDark : AppColors.textGrey,
                        fontWeight: i == reached
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 18),
          const Text(
            'Items',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...o.items.map(
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  FoodImage(
                    url: i.imageUrl,
                    height: 48,
                    width: 48,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${i.quantity}× ${i.name}',
                      style: const TextStyle(color: AppColors.textDark),
                    ),
                  ),
                  Text(
                    _money(i.price * i.quantity),
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(color: AppColors.border),
          _row('Delivery fee', _money(o.deliveryFee)),
          _row('Total', _money(o.total), bold: true),
          const SizedBox(height: 14),
          if (o.address.isNotEmpty) _info(Icons.location_on_outlined, o.address),
          if (o.phone.isNotEmpty) _info(Icons.phone_outlined, o.phone),
          if (o.paymentMethod.isNotEmpty)
            _info(Icons.payments_outlined, o.paymentMethod),
        ],
      ),
    ),
  );
}

Widget _row(String l, String v, {bool bold = false}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 3),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        l,
        style: TextStyle(
          color: bold ? AppColors.primary : AppColors.textGrey,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      Text(
        v,
        style: TextStyle(
          color: bold ? AppColors.secondary : AppColors.textDark,
          fontSize: bold ? 17 : 14,
          fontWeight: bold ? FontWeight.bold : FontWeight.w600,
        ),
      ),
    ],
  ),
);

Widget _info(IconData icon, String text) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: AppColors.secondary),
      const SizedBox(width: 10),
      Expanded(
        child: Text(text, style: const TextStyle(color: AppColors.textDark)),
      ),
    ],
  ),
);
