import 'package:ecommerce_app/controllers/order_controller.dart';
import 'package:ecommerce_app/models/order_model.dart';
import 'package:ecommerce_app/screen/check%20out%20flow/order_confirmation_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../utils/app_textstyle.dart';
import '../widgets/custom_textfield.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cart = Get.find<CartController>();
  final _auth = Get.find<AuthController>();
  final _orderCtrl = Get.find<OrderController>();

  // Billing form controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();

  int _selectedPayment = 0;
  final _paymentMethods = ['Cash on Delivery', 'JazzCash', 'Credit/Debit Card'];

  @override
  void initState() {
    super.initState();
    // Pre-fill with user info
    _nameCtrl.text = _auth.user?.name ?? '';
    _emailCtrl.text = _auth.user?.email ?? '';
    _phoneCtrl.text = _auth.user?.phone ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Text(
          'Checkout',
          style: AppTextstyle.withColor(
            AppTextstyle.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Billing Info ──────────────────────────────────────────
              _sectionHeader(
                context,
                isDark,
                'Billing Information',
                Icons.person_outline,
              ),
              const SizedBox(height: 12),

              CustomTextfield(
                label: 'Full Name',
                prefixIcon: Icons.person_outline,
                controller: _nameCtrl,
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              CustomTextfield(
                label: 'Email',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                controller: _emailCtrl,
                validator: (v) {
                  if (v?.isEmpty ?? true) return 'Required';
                  if (!GetUtils.isEmail(v!)) return 'Invalid email';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomTextfield(
                label: 'Phone Number',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                controller: _phoneCtrl,
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              CustomTextfield(
                label: 'Street Address',
                prefixIcon: Icons.home_outlined,
                controller: _addressCtrl,
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomTextfield(
                      label: 'City',
                      prefixIcon: Icons.location_city_outlined,
                      controller: _cityCtrl,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextfield(
                      label: 'Postal Code',
                      prefixIcon: Icons.markunread_mailbox_outlined,
                      keyboardType: TextInputType.number,
                      controller: _postalCtrl,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomTextfield(
                label: 'Country',
                prefixIcon: Icons.flag_outlined,
                controller: _countryCtrl,
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),

              const SizedBox(height: 24),

              // ─── Payment Method ────────────────────────────────────────
              _sectionHeader(
                context,
                isDark,
                'Payment Method',
                Icons.payment_outlined,
              ),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: _paymentMethods.asMap().entries.map((e) {
                    return Column(
                      children: [
                        RadioListTile<int>(
                          value: e.key,
                          groupValue: _selectedPayment,
                          activeColor: Theme.of(context).primaryColor,
                          onChanged: (v) =>
                              setState(() => _selectedPayment = v!),
                          title: Text(
                            e.value,
                            style: AppTextstyle.withColor(
                              AppTextstyle.bodymedium,
                              isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          secondary: Icon(
                            e.key == 0
                                ? Icons.money_outlined
                                : e.key == 1
                                ? Icons.account_balance_wallet_outlined
                                : Icons.credit_card,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        if (e.key < _paymentMethods.length - 1)
                          Divider(
                            height: 1,
                            indent: 16,
                            color: isDark ? Colors.grey[800] : Colors.grey[200],
                          ),
                      ],
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 24),

              // ─── Order Summary ─────────────────────────────────────────
              _sectionHeader(
                context,
                isDark,
                'Order Summary',
                Icons.receipt_outlined,
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Obx(
                  () => Column(
                    children: [
                      _priceRow(
                        context,
                        isDark,
                        'Subtotal',
                        'Rs ${_cart.subtotal.toStringAsFixed(0)}',
                      ),
                      _priceRow(
                        context,
                        isDark,
                        'Shipping',
                        _cart.shippingFee == 0
                            ? 'Free'
                            : 'Rs ${_cart.shippingFee.toStringAsFixed(0)}',
                        valueColor: _cart.shippingFee == 0
                            ? Colors.green
                            : null,
                      ),
                      _priceRow(
                        context,
                        isDark,
                        'Discount (10%)',
                        '- Rs ${_cart.discount.toStringAsFixed(0)}',
                        valueColor: Colors.green,
                      ),
                      Divider(
                        height: 16,
                        color: isDark ? Colors.grey[800] : Colors.grey[200],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: AppTextstyle.withColor(
                              AppTextstyle.withWeight(
                                AppTextstyle.h3,
                                FontWeight.bold,
                              ),
                              isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          Text(
                            'Rs ${_cart.total.toStringAsFixed(0)}',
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
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ─── Place Order button ────────────────────────────────────
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _orderCtrl.isLoading.value ? null : _placeOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _orderCtrl.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Place Order',
                            style: AppTextstyle.withColor(
                              AppTextstyle.buttonmedium,
                              Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _placeOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final billing = BillingInfo(
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      country: _countryCtrl.text.trim(),
      postalCode: _postalCtrl.text.trim(),
    );

    final orderId = await _orderCtrl.placeOrder(
      billingInfo: billing,
      paymentMethod: _paymentMethods[_selectedPayment],
    );

    if (orderId != null) {
      Get.off(
        () => OrderConfirmationScreen(
          orderId: '#$orderId',
          total: _cart.total,
          billing: billing,
          paymentMethod: _paymentMethods[_selectedPayment],
        ),
      );
    }
  }

  Widget _sectionHeader(
    BuildContext context,
    bool isDark,
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTextstyle.withColor(
            AppTextstyle.withWeight(AppTextstyle.bodymedium, FontWeight.w600),
            isDark ? Colors.white : Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _priceRow(
    BuildContext context,
    bool isDark,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextstyle.withColor(
              AppTextstyle.bodymedium,
              isDark ? Colors.grey[400]! : Colors.grey[600]!,
            ),
          ),
          Text(
            value,
            style: AppTextstyle.withColor(
              AppTextstyle.bodymedium,
              valueColor ?? (isDark ? Colors.white : Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}
