import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/product_controller.dart';
import '../../utils/app_textstyle.dart';

class AdminDashboardScreen extends StatelessWidget {
  final void Function(int) onNavigate;
  const AdminDashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = Get.find<AuthController>();
    final pc = Get.find<ProductController>();
    final oc = Get.find<OrderController>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Dashboard',
          style: AppTextstyle.withColor(
            AppTextstyle.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _confirmLogout(context, auth),
            icon: Icon(
              Icons.logout,
              color: isDark ? Colors.white : Colors.black,
            ),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Welcome card ──────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).primaryColor,
                    Theme.of(context).primaryColor.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: AppTextstyle.withColor(
                            AppTextstyle.bodymedium,
                            Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          auth.user?.name ?? 'Admin',
                          style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                              AppTextstyle.h2,
                              FontWeight.bold,
                            ),
                            Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Here's what's happening today",
                          style: AppTextstyle.withColor(
                            AppTextstyle.bodysmall,
                            Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ─── Overview header ───────────────────────────────────────
            Text(
              'Overview',
              style: AppTextstyle.withColor(
                AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 12),

            // ✅ KEY FIX: Use two Rows of fixed-height SizedBox cards
            // instead of GridView. GridView with childAspectRatio
            // miscalculates height on different devices → overflow.
            Obx(() {
              final totalOrders = oc.allOrders.length;
              final pendingOrders = oc.pendingCount;
              final totalProducts = pc.allProducts.length;
              final revenue = oc.totalRevenue;

              return Column(
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _statCard(
                            context,
                            isDark,
                            icon: Icons.shopping_bag_outlined,
                            label: 'Total Orders',
                            value: '$totalOrders',
                            color: Colors.blue,
                            onTap: () => onNavigate(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            context,
                            isDark,
                            icon: Icons.pending_outlined,
                            label: 'Pending',
                            value: '$pendingOrders',
                            color: Colors.orange,
                            onTap: () => onNavigate(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _statCard(
                            context,
                            isDark,
                            icon: Icons.inventory_2_outlined,
                            label: 'Products',
                            value: '$totalProducts',
                            color: Colors.purple,
                            onTap: () => onNavigate(1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _statCard(
                            context,
                            isDark,
                            icon: Icons.attach_money,
                            label: 'Revenue',
                            value: 'Rs ${_formatRevenue(revenue)}',
                            color: Colors.green,
                            onTap: () => onNavigate(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 24),

            // ─── Quick actions ─────────────────────────────────────────
            Text(
              'Quick Actions',
              style: AppTextstyle.withColor(
                AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.add_box_outlined,
                    label: 'Add Product',
                    color: Theme.of(context).primaryColor,
                    onTap: () => onNavigate(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.receipt_long_outlined,
                    label: 'View Orders',
                    color: Colors.orange,
                    onTap: () => onNavigate(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.people_outline,
                    label: 'Manage Users',
                    color: Colors.blue,
                    onTap: () => onNavigate(3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.bar_chart,
                    label: 'Analytics',
                    color: Colors.green,
                    onTap: () {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ─── Recent orders ─────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Orders',
                  style: AppTextstyle.withColor(
                    AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                    isDark ? Colors.white : Colors.black,
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigate(2),
                  child: Text(
                    'View All',
                    style: AppTextstyle.withColor(
                      AppTextstyle.bodysmall,
                      Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Obx(() {
              final recent = oc.allOrders.take(5).toList();
              if (recent.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      'No orders yet',
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodymedium,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!,
                      ),
                    ),
                  ),
                );
              }
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withOpacity(0.2)
                          : Colors.grey.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: recent.asMap().entries.map((entry) {
                    final i = entry.key;
                    final order = entry.value;
                    final statusColor = _statusColor(order.status.name);
                    return Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_outlined,
                              color: statusColor,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            '#${order.id.substring(0, 8).toUpperCase()}',
                            style: AppTextstyle.withColor(
                              AppTextstyle.withWeight(
                                AppTextstyle.bodymedium,
                                FontWeight.w600,
                              ),
                              isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          subtitle: Text(
                            order.userName,
                            style: AppTextstyle.withColor(
                              AppTextstyle.bodysmall,
                              isDark ? Colors.grey[400]! : Colors.grey[600]!,
                            ),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Rs ${order.total.toStringAsFixed(0)}',
                                style: AppTextstyle.withColor(
                                  AppTextstyle.withWeight(
                                    AppTextstyle.bodysmall,
                                    FontWeight.bold,
                                  ),
                                  Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  order.status.name,
                                  style: AppTextstyle.withColor(
                                    AppTextstyle.bodysmall,
                                    statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < recent.length - 1)
                          Divider(
                            height: 1,
                            indent: 16,
                            color: isDark ? Colors.grey[800] : Colors.grey[200],
                          ),
                      ],
                    );
                  }).toList(),
                ),
              );
            }),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: AppTextstyle.withColor(
                      AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                      isDark ? Colors.white : Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: AppTextstyle.withColor(
                      AppTextstyle.bodysmall,
                      isDark ? Colors.grey[400]! : Colors.grey[600]!,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: AppTextstyle.withColor(
                  AppTextstyle.withWeight(
                    AppTextstyle.bodysmall,
                    FontWeight.w600,
                  ),
                  color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.indigo;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatRevenue(double revenue) {
    if (revenue >= 100000) {
      return '${(revenue / 100000).toStringAsFixed(1)}L';
    } else if (revenue >= 1000) {
      return '${(revenue / 1000).toStringAsFixed(1)}K';
    }
    return revenue.toStringAsFixed(0);
  }

  void _confirmLogout(BuildContext context, AuthController auth) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await auth.signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
