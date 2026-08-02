import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/order_controller.dart';
import '../../models/order_model.dart';
import '../../utils/app_textstyle.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final oc = Get.find<OrderController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          // ✅ Fix: no spurious back button
          automaticallyImplyLeading: false,
          title: Text(
            'Orders',
            style: AppTextstyle.withColor(
              AppTextstyle.h3,
              isDark ? Colors.white : Colors.black,
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            labelColor: Theme.of(context).primaryColor,
            unselectedLabelColor: isDark ? Colors.grey[400] : Colors.grey[600],
            indicatorColor: Theme.of(context).primaryColor,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Pending'),
              Tab(text: 'Processing'),
              Tab(text: 'Shipped'),
              Tab(text: 'Delivered'),
            ],
          ),
        ),
        body: Obx(() {
          final all = oc.allOrders;
          return TabBarView(
            children: [
              _list(context, isDark, all, oc),
              _list(
                context,
                isDark,
                all.where((o) => o.status == OrderStatus.pending).toList(),
                oc,
              ),
              _list(
                context,
                isDark,
                all.where((o) => o.status == OrderStatus.processing).toList(),
                oc,
              ),
              _list(
                context,
                isDark,
                all.where((o) => o.status == OrderStatus.shipped).toList(),
                oc,
              ),
              _list(
                context,
                isDark,
                all.where((o) => o.status == OrderStatus.delivered).toList(),
                oc,
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    bool isDark,
    List<OrderModel> orders,
    OrderController oc,
  ) {
    if (orders.isEmpty) {
      return Center(
        child: Text(
          'No orders in this category',
          style: AppTextstyle.withColor(
            AppTextstyle.bodymedium,
            isDark ? Colors.grey[400]! : Colors.grey[600]!,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (ctx, i) => _orderCard(context, isDark, orders[i], oc),
    );
  }

  Widget _orderCard(
    BuildContext context,
    bool isDark,
    OrderModel order,
    OrderController oc,
  ) {
    final statusColor = _statusColor(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${order.id.substring(0, 8).toUpperCase()}',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(
                          AppTextstyle.bodymedium,
                          FontWeight.w600,
                        ),
                        isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    Text(
                      '${order.userName}  •  ${_formatDate(order.createdAt)}',
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodysmall,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.statusLabel,
                    style: AppTextstyle.withColor(
                      AppTextstyle.bodysmall,
                      statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            color: isDark ? Colors.grey[800] : Colors.grey[200],
          ),

          // Customer info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              children: [
                _infoRow(isDark, Icons.person_outline, order.billing.fullName),
                const SizedBox(height: 4),
                _infoRow(isDark, Icons.email_outlined, order.userEmail),
                const SizedBox(height: 4),
                _infoRow(isDark, Icons.phone_outlined, order.billing.phone),
                const SizedBox(height: 4),
                _infoRow(
                  isDark,
                  Icons.location_on_outlined,
                  '${order.billing.address}, ${order.billing.city}, ${order.billing.country}',
                ),
                const SizedBox(height: 4),
                _infoRow(isDark, Icons.payment_outlined, order.paymentMethod),
              ],
            ),
          ),

          Divider(
            height: 1,
            color: isDark ? Colors.grey[800] : Colors.grey[200],
          ),

          // Items summary
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: order.items
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.product.name} (${item.selectedSize}) x${item.quantity}',
                              style: AppTextstyle.withColor(
                                AppTextstyle.bodysmall,
                                isDark ? Colors.grey[300]! : Colors.grey[700]!,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'Rs ${item.totalPrice.toStringAsFixed(0)}',
                            style: AppTextstyle.withColor(
                              AppTextstyle.withWeight(
                                AppTextstyle.bodysmall,
                                FontWeight.w600,
                              ),
                              Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          Divider(
            height: 1,
            color: isDark ? Colors.grey[800] : Colors.grey[200],
          ),

          // Total + status change
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Amount',
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodysmall,
                        isDark ? Colors.grey[400]! : Colors.grey[500]!,
                      ),
                    ),
                    Text(
                      'Rs ${order.total.toStringAsFixed(0)}',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(
                          AppTextstyle.h3,
                          FontWeight.bold,
                        ),
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showStatusDialog(order, oc),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Update Status'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(bool isDark, IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 14,
          color: isDark ? Colors.grey[500] : Colors.grey[500],
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: AppTextstyle.withColor(
              AppTextstyle.bodysmall,
              isDark ? Colors.grey[300]! : Colors.grey[700]!,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showStatusDialog(OrderModel order, OrderController oc) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Update Order Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: OrderStatus.values.map((s) {
            final color = _statusColor(s);
            return ListTile(
              onTap: () {
                oc.updateOrderStatus(order.id, s);
                Get.back();
              },
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(
                  order.status == s ? Icons.check : Icons.circle_outlined,
                  color: color,
                  size: 16,
                ),
              ),
              title: Text(s.name.capitalize ?? s.name),
              selected: order.status == s,
              selectedColor: color,
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.processing:
        return Colors.blue;
      case OrderStatus.shipped:
        return Colors.indigo;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  String _formatDate(DateTime date) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${m[date.month - 1]} ${date.day}';
  }
}

// Helper extension to access billing in order
extension OrderBillingExt on OrderModel {
  BillingInfo get billing => billingInfo;
}
