import 'package:ecommerce_app/screen/main%20app/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/order_model.dart';
import '../../utils/app_textstyle.dart';
import 'my_orders_screen.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String orderId;
  final double total;
  final BillingInfo billing;
  final String paymentMethod;

  const OrderConfirmationScreen({
    super.key,
    required this.orderId,
    required this.total,
    required this.billing,
    required this.paymentMethod,
  });

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _fade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 32),

              // Animated checkmark
              ScaleTransition(
                scale: _scale,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 72,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              FadeTransition(
                opacity: _fade,
                child: Column(
                  children: [
                    Text(
                      'Order Placed! 🎉',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(
                          AppTextstyle.h1,
                          FontWeight.bold,
                        ),
                        isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Thank you for your purchase.\nWe\'ll notify you when it\'s on the way.',
                      textAlign: TextAlign.center,
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodymedium,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Order card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? Colors.black.withOpacity(0.2)
                                : Colors.grey.withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _detailRow(
                            context,
                            isDark,
                            Icons.receipt_long_outlined,
                            'Order ID',
                            widget.orderId,
                            Theme.of(context).primaryColor,
                          ),
                          _divider(isDark),
                          _detailRow(
                            context,
                            isDark,
                            Icons.attach_money,
                            'Total Paid',
                            'Rs ${widget.total.toStringAsFixed(0)}',
                            Colors.green,
                          ),
                          _divider(isDark),
                          _detailRow(
                            context,
                            isDark,
                            Icons.payment_outlined,
                            'Payment',
                            widget.paymentMethod,
                            null,
                          ),
                          _divider(isDark),
                          _detailRow(
                            context,
                            isDark,
                            Icons.location_on_outlined,
                            'Deliver To',
                            '${widget.billing.address}, ${widget.billing.city}',
                            null,
                          ),
                          _divider(isDark),
                          _detailRow(
                            context,
                            isDark,
                            Icons.local_shipping_outlined,
                            'Estimated',
                            _estimatedDate(),
                            null,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Progress tracker
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Progress',
                            style: AppTextstyle.withColor(
                              AppTextstyle.withWeight(
                                AppTextstyle.bodymedium,
                                FontWeight.w600,
                              ),
                              isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _progressStep(
                            context,
                            isDark,
                            Icons.check_circle,
                            'Order Confirmed',
                            'Just now',
                            true,
                            false,
                          ),
                          _progressStep(
                            context,
                            isDark,
                            Icons.inventory_2_outlined,
                            'Processing',
                            'Within 24 hrs',
                            false,
                            false,
                          ),
                          _progressStep(
                            context,
                            isDark,
                            Icons.local_shipping_outlined,
                            'Shipped',
                            '1-2 days',
                            false,
                            false,
                          ),
                          _progressStep(
                            context,
                            isDark,
                            Icons.home_outlined,
                            'Delivered',
                            _estimatedDate(),
                            false,
                            true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            Get.offAll(() => const MyOrdersScreen()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Track My Order',
                          style: AppTextstyle.withColor(
                            AppTextstyle.buttonmedium,
                            Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Get.offAll(() => const MainScreen()),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(
                            color: Theme.of(context).primaryColor,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Continue Shopping',
                          style: AppTextstyle.withColor(
                            AppTextstyle.buttonmedium,
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    bool isDark,
    IconData icon,
    String label,
    String value,
    Color? valueColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextstyle.withColor(
                    AppTextstyle.bodysmall,
                    isDark ? Colors.grey[500]! : Colors.grey[500]!,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextstyle.withColor(
                    AppTextstyle.withWeight(
                      AppTextstyle.bodymedium,
                      FontWeight.w500,
                    ),
                    valueColor ?? (isDark ? Colors.white : Colors.black),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(bool isDark) =>
      Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[200]);

  Widget _progressStep(
    BuildContext context,
    bool isDark,
    IconData icon,
    String title,
    String sub,
    bool done,
    bool isLast,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: done
                    ? Colors.green
                    : isDark
                    ? Colors.grey[800]
                    : Colors.grey[200],
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 16,
                color: done ? Colors.white : Colors.grey[500],
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: done
                    ? Colors.green
                    : isDark
                    ? Colors.grey[800]
                    : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextstyle.withColor(
                    AppTextstyle.withWeight(
                      AppTextstyle.bodymedium,
                      done ? FontWeight.w600 : FontWeight.normal,
                    ),
                    done
                        ? (isDark ? Colors.white : Colors.black)
                        : (isDark ? Colors.grey[400]! : Colors.grey[500]!),
                  ),
                ),
                Text(
                  sub,
                  style: AppTextstyle.withColor(
                    AppTextstyle.bodysmall,
                    isDark ? Colors.grey[600]! : Colors.grey[400]!,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _estimatedDate() {
    final d = DateTime.now().add(const Duration(days: 4));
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
    return '${m[d.month - 1]} ${d.day}, ${d.year}';
  }
}
