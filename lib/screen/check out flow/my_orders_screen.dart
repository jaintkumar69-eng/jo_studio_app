import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/order_controller.dart';
import '../../models/order_model.dart';
import '../../utils/app_textstyle.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OrderController orderCtrl = Get.find<OrderController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Get.back(),
            icon: Icon(Icons.arrow_back_ios,
                color: isDark ? Colors.white : Colors.black),
          ),
          title: Text('My Orders',
              style: AppTextstyle.withColor(
                  AppTextstyle.h3, isDark ? Colors.white : Colors.black)),
          bottom: TabBar(
            labelColor: Theme.of(context).primaryColor,
            unselectedLabelColor:
                isDark ? Colors.grey[400] : Colors.grey[600],
            indicatorColor: Theme.of(context).primaryColor,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Active'),
              Tab(text: 'Delivered'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: Obx(() {
          final all = orderCtrl.myOrders;
          final active = all
              .where((o) =>
                  o.status == OrderStatus.pending ||
                  o.status == OrderStatus.processing ||
                  o.status == OrderStatus.shipped)
              .toList();
          final delivered =
              all.where((o) => o.status == OrderStatus.delivered).toList();
          final cancelled =
              all.where((o) => o.status == OrderStatus.cancelled).toList();

          return TabBarView(
            children: [
              _buildList(context, isDark, all),
              _buildList(context, isDark, active),
              _buildList(context, isDark, delivered),
              _buildList(context, isDark, cancelled),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildList(
      BuildContext context, bool isDark, List<OrderModel> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined,
                size: 72,
                color: isDark ? Colors.grey[600] : Colors.grey[400]),
            const SizedBox(height: 16),
            Text('No orders here',
                style: AppTextstyle.withColor(AppTextstyle.h3,
                    isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 8),
            Text('Your orders will appear here',
                style: AppTextstyle.withColor(AppTextstyle.bodymedium,
                    isDark ? Colors.grey[400]! : Colors.grey[600]!)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (ctx, i) => _buildOrderCard(ctx, isDark, orders[i]),
    );
  }

  Widget _buildOrderCard(
      BuildContext context, bool isDark, OrderModel order) {
    final statusColor = _statusColor(order.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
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
                    Text('Order ${order.id.substring(0, 8).toUpperCase()}',
                        style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                                AppTextstyle.bodymedium, FontWeight.w600),
                            isDark ? Colors.white : Colors.black)),
                    const SizedBox(height: 2),
                    Text(_formatDate(order.createdAt),
                        style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                            isDark ? Colors.grey[400]! : Colors.grey[600]!)),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(order.statusLabel,
                      style: AppTextstyle.withColor(
                          AppTextstyle.bodysmall, statusColor)),
                ),
              ],
            ),
          ),
          Divider(
              height: 1,
              color: isDark ? Colors.grey[800] : Colors.grey[200]),

          // Items preview
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: order.items.take(2).map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: item.product.imageurl.startsWith('http')
                              ? CachedNetworkImage(
                                  imageUrl: item.product.imageurl,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => Container(
                                      color: Colors.grey.shade200),
                                  errorWidget: (_, __, ___) => Container(
                                      color: Colors.grey.shade200,
                                      child:
                                          const Icon(Icons.image_not_supported, size: 20)),
                                )
                              : Image.asset(item.product.imageurl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.image_not_supported, size: 20))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.product.name,
                                style: AppTextstyle.withColor(
                                    AppTextstyle.bodymedium,
                                    isDark ? Colors.white : Colors.black),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            Text('Qty: ${item.quantity}  •  Size: ${item.selectedSize}',
                                style: AppTextstyle.withColor(
                                    AppTextstyle.bodysmall,
                                    isDark
                                        ? Colors.grey[400]!
                                        : Colors.grey[600]!)),
                          ],
                        ),
                      ),
                      Text('Rs ${item.totalPrice.toStringAsFixed(0)}',
                          style: AppTextstyle.withColor(
                              AppTextstyle.withWeight(
                                  AppTextstyle.bodymedium, FontWeight.w600),
                              Theme.of(context).primaryColor)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          if (order.items.length > 2)
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),
              child: Text(
                '+${order.items.length - 2} more item(s)',
                style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                    Theme.of(context).primaryColor),
              ),
            ),

          Divider(
              height: 1,
              color: isDark ? Colors.grey[800] : Colors.grey[200]),

          // Footer total + action
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total',
                        style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                            isDark ? Colors.grey[400]! : Colors.grey[500]!)),
                    Text('Rs ${order.total.toStringAsFixed(0)}',
                        style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                                AppTextstyle.h3, FontWeight.bold),
                            Theme.of(context).primaryColor)),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: order.status == OrderStatus.delivered
                        ? Colors.green
                        : Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                  ),
                  child: Text(
                    order.status == OrderStatus.delivered
                        ? 'Reorder'
                        : order.status == OrderStatus.cancelled
                            ? 'View Details'
                            : 'Track Order',
                    style: AppTextstyle.withColor(
                        AppTextstyle.buttonmedium, Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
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
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
