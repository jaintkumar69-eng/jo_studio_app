// ─────────────────────────────────────────────────────────────────────────────
// notifications_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_textstyle.dart';

class _Notif {
  final String title, message, time;
  final IconData icon;
  final Color color;
  bool read;
  _Notif({required this.title, required this.message, required this.time,
      required this.icon, required this.color, this.read = false});
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<_Notif> _items = [
    _Notif(title: 'Order Shipped 🚚', message: 'Your order has been shipped and is on the way!',
        time: '2 min ago', icon: Icons.local_shipping_outlined, color: Colors.blue),
    _Notif(title: 'Flash Sale 🔥', message: 'Hurry! 40% off on selected items. Ends soon.',
        time: '1 hr ago', icon: Icons.local_offer_outlined, color: Colors.orange, read: true),
    _Notif(title: 'Order Delivered ✅', message: 'Your recent order has been delivered.',
        time: '2 hrs ago', icon: Icons.check_circle_outline, color: Colors.green),
    _Notif(title: 'Payment Successful 💳', message: 'Payment processed successfully.',
        time: 'Yesterday', icon: Icons.payment_outlined, color: Colors.purple, read: true),
    _Notif(title: 'New Arrivals 🆕', message: 'Check out the latest collection just dropped.',
        time: '2 days ago', icon: Icons.new_releases_outlined, color: Colors.red, read: true),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unread = _items.where((n) => !n.read).length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : Colors.black),
        ),
        title: Text('Notifications',
            style: AppTextstyle.withColor(AppTextstyle.h3, isDark ? Colors.white : Colors.black)),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () => setState(() { for (final n in _items) n.read = true; }),
              child: Text('Mark all read',
                  style: AppTextstyle.withColor(AppTextstyle.bodysmall, Theme.of(context).primaryColor)),
            ),
        ],
      ),
      body: _items.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.notifications_none, size: 72,
                  color: isDark ? Colors.grey[600] : Colors.grey[400]),
              const SizedBox(height: 16),
              Text('No notifications', style: AppTextstyle.withColor(
                  AppTextstyle.h3, isDark ? Colors.white : Colors.black)),
            ]))
          : ListView.separated(
              itemCount: _items.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[200]),
              itemBuilder: (ctx, i) {
                final n = _items[i];
                return Dismissible(
                  key: Key('notif_$i'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) => setState(() => _items.removeAt(i)),
                  child: InkWell(
                    onTap: () => setState(() => n.read = true),
                    child: Container(
                      color: n.read ? Colors.transparent : Theme.of(context).primaryColor.withOpacity(0.05),
                      padding: const EdgeInsets.all(16),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: n.color.withOpacity(0.12), shape: BoxShape.circle),
                          child: Icon(n.icon, color: n.color, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(n.title,
                                style: AppTextstyle.withColor(
                                    AppTextstyle.withWeight(AppTextstyle.bodymedium,
                                        n.read ? FontWeight.normal : FontWeight.w600),
                                    isDark ? Colors.white : Colors.black))),
                            if (!n.read)
                              Container(width: 8, height: 8,
                                  decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor, shape: BoxShape.circle)),
                          ]),
                          const SizedBox(height: 4),
                          Text(n.message, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                                  isDark ? Colors.grey[400]! : Colors.grey[600]!)),
                          const SizedBox(height: 4),
                          Text(n.time, style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                              isDark ? Colors.grey[600]! : Colors.grey[400]!)),
                        ])),
                      ]),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// help_center_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});
  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  final _faqs = [
    {'q': 'How do I track my order?', 'a': 'Go to Account → My Orders, then tap on the order to see real-time tracking updates.'},
    {'q': 'What is the return policy?', 'a': 'We offer 30-day returns for items in original condition. Go to My Orders → select item → Return.'},
    {'q': 'How do I cancel my order?', 'a': 'Orders can be cancelled within 1 hour of placement from My Orders screen.'},
    {'q': 'What payment methods are accepted?', 'a': 'We accept Cash on Delivery, JazzCash, and Credit/Debit Cards.'},
    {'q': 'How long does delivery take?', 'a': 'Standard delivery takes 3-5 business days. Express delivery available for major cities.'},
    {'q': 'Is my payment information secure?', 'a': 'Yes. All payments use SSL encryption and PCI-DSS compliant gateways.'},
    {'q': 'How do I change my delivery address?', 'a': 'Contact support within 1 hour of placing your order to change the address.'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = _query.isEmpty
        ? _faqs
        : _faqs.where((f) =>
            f['q']!.toLowerCase().contains(_query.toLowerCase()) ||
            f['a']!.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(),
            icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : Colors.black)),
        title: Text('Help Center', style: AppTextstyle.withColor(
            AppTextstyle.h3, isDark ? Colors.white : Colors.black)),
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          // Hero
          Container(
            width: double.infinity, margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.7)
                ]),
                borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.support_agent, color: Colors.white, size: 36),
              const SizedBox(height: 12),
              Text('How can we help?',
                  style: AppTextstyle.withColor(
                      AppTextstyle.withWeight(AppTextstyle.h2, FontWeight.bold), Colors.white)),
              const SizedBox(height: 4),
              Text('Browse FAQs or contact support',
                  style: AppTextstyle.withColor(AppTextstyle.bodymedium, Colors.white70)),
            ]),
          ),
          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search FAQs...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.close),
                        onPressed: () { _searchCtrl.clear(); setState(() => _query = ''); })
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey[300]!)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Contact options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(child: _contactCard(context, isDark, Icons.chat_outlined, 'Live Chat', Colors.blue)),
              const SizedBox(width: 10),
              Expanded(child: _contactCard(context, isDark, Icons.email_outlined, 'Email', Colors.green)),
              const SizedBox(width: 10),
              Expanded(child: _contactCard(context, isDark, Icons.phone_outlined, 'Call Us', Colors.orange)),
            ]),
          ),
          const SizedBox(height: 20),
          // FAQs
          if (filtered.isEmpty)
            Padding(padding: const EdgeInsets.all(32),
                child: Text('No results for "$_query"',
                    style: AppTextstyle.withColor(AppTextstyle.bodymedium,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!)))
          else
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16)),
              child: Column(children: filtered.asMap().entries.map((e) => Column(children: [
                ExpansionTile(
                  title: Text(e.value['q']!,
                      style: AppTextstyle.withColor(
                          AppTextstyle.withWeight(AppTextstyle.bodymedium, FontWeight.w500),
                          isDark ? Colors.white : Colors.black)),
                  iconColor: Theme.of(context).primaryColor,
                  children: [Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(e.value['a']!,
                          style: AppTextstyle.withColor(AppTextstyle.bodymedium,
                              isDark ? Colors.grey[400]! : Colors.grey[600]!)))],
                ),
                if (e.key < filtered.length - 1)
                  Divider(height: 1, indent: 16, color: isDark ? Colors.grey[800] : Colors.grey[200]),
              ])).toList()),
            ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _contactCard(BuildContext context, bool isDark, IconData icon,
      String label, Color color) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? Colors.grey[800]! : Colors.grey[200]!)),
        child: Column(children: [
          Container(padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 22)),
          const SizedBox(height: 8),
          Text(label, style: AppTextstyle.withColor(
              AppTextstyle.withWeight(AppTextstyle.bodysmall, FontWeight.w600),
              isDark ? Colors.white : Colors.black), textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// privacy_policy_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
class PrivacyPolicyScreen extends StatelessWidget {
  final bool isPrivacyPolicy;
  const PrivacyPolicyScreen({super.key, required this.isPrivacyPolicy});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = isPrivacyPolicy ? 'Privacy Policy' : 'Terms of Service';

    final sections = isPrivacyPolicy ? [
      {'t': '1. Information We Collect', 'c': 'We collect your name, email, phone, and payment info when you register or purchase. Usage data and device info are also collected to improve our services.'},
      {'t': '2. How We Use Your Information', 'c': 'We process orders, send updates, improve features, provide support, prevent fraud, and comply with legal obligations.'},
      {'t': '3. Data Sharing', 'c': 'We never sell your data. We share with trusted partners (payment processors, delivery services) bound by confidentiality agreements.'},
      {'t': '4. Data Security', 'c': 'We use SSL encryption, secure servers, and regular security audits to protect your information.'},
      {'t': '5. Your Rights', 'c': 'You may access, correct, or delete your data anytime via Account Settings. You can opt out of marketing anytime.'},
      {'t': '6. Cookies', 'c': 'We use cookies to enhance your experience and analyze traffic. You can control these in your device settings.'},
    ] : [
      {'t': '1. Acceptance of Terms', 'c': 'By using Fashion Store, you agree to these Terms. If you disagree, please discontinue use.'},
      {'t': '2. Account Responsibility', 'c': 'Keep your credentials secure. You are responsible for all activity under your account.'},
      {'t': '3. Products & Pricing', 'c': 'Prices and availability may change at any time. All prices are subject to applicable taxes.'},
      {'t': '4. Orders & Payments', 'c': 'We may cancel orders at our discretion. Payment is due at order placement.'},
      {'t': '5. Returns & Refunds', 'c': '30-day returns for original condition items. Refunds processed in 5-7 business days.'},
      {'t': '6. Intellectual Property', 'c': 'All content is the property of Fashion Store or its suppliers. Unauthorized use is prohibited.'},
      {'t': '7. Limitation of Liability', 'c': 'Fashion Store is not liable for indirect damages. Our liability is limited to the purchase amount.'},
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(),
            icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : Colors.black)),
        title: Text(title, style: AppTextstyle.withColor(
            AppTextstyle.h3, isDark ? Colors.white : Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(isPrivacyPolicy ? Icons.privacy_tip_outlined : Icons.description_outlined,
                    color: Theme.of(context).primaryColor, size: 36),
                const SizedBox(height: 12),
                Text(title, style: AppTextstyle.withColor(
                    AppTextstyle.withWeight(AppTextstyle.h2, FontWeight.bold),
                    isDark ? Colors.white : Colors.black)),
                const SizedBox(height: 4),
                Text('Last updated: June 1, 2026',
                    style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!)),
              ])),
          const SizedBox(height: 24),
          ...sections.map((s) => Container(
              margin: const EdgeInsets.only(bottom: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s['t']!, style: AppTextstyle.withColor(
                    AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                    isDark ? Colors.white : Colors.black)),
                const SizedBox(height: 8),
                Text(s['c']!, style: AppTextstyle.withColor(AppTextstyle.bodymedium,
                    isDark ? Colors.grey[300]! : Colors.grey[700]!)),
              ]))),
          Container(width: double.infinity, padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? Colors.grey[800]! : Colors.grey[200]!)),
              child: Column(children: [
                Text('Questions about our $title?',
                    style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(AppTextstyle.bodymedium, FontWeight.w500),
                        isDark ? Colors.white : Colors.black), textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text('legal@fashionstore.com',
                    style: AppTextstyle.withColor(AppTextstyle.bodymedium,
                        Theme.of(context).primaryColor), textAlign: TextAlign.center),
              ])),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
