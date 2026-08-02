import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/screen/account%20section/support_screens.dart';
import 'package:ecommerce_app/screen/check%20out%20flow/my_orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../utils/app_textstyle.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final orderCtrl = Get.find<OrderController>();
    final wishlist = Get.find<WishlistController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'My Account',
          style: AppTextstyle.withColor(
            AppTextstyle.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const SettingsScreen()),
            icon: Icon(
              Icons.settings_outlined,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ─── Profile Header ─────────────────────────────────────────
            Obx(() {
              final user = auth.user;
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Theme.of(
                            context,
                          ).primaryColor.withOpacity(0.2),
                          child: user?.avatarUrl.isNotEmpty == true
                              ? ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: user!.avatarUrl,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) => Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Theme.of(context).primaryColor,
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () =>
                                Get.to(() => const EditProfileScreen()),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(
                                    context,
                                  ).scaffoldBackgroundColor,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.name ?? 'Guest',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(
                          AppTextstyle.h2,
                          FontWeight.bold,
                        ),
                        isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodymedium,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Stats row
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Obx(
                            () => _stat(
                              context,
                              isDark,
                              '${orderCtrl.myOrders.length}',
                              'Orders',
                            ),
                          ),
                          _vDivider(isDark),
                          Obx(
                            () => _stat(
                              context,
                              isDark,
                              '${wishlist.wishlistItems.length}',
                              'Wishlist',
                            ),
                          ),
                          _vDivider(isDark),
                          Obx(
                            () => _stat(
                              context,
                              isDark,
                              '${orderCtrl.myOrders.where((o) => o.status.name == 'delivered').length}',
                              'Delivered',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),

            // ─── Orders & Shipping ───────────────────────────────────────
            _menuSection(context, isDark, 'Shopping', [
              _TileData(
                Icons.shopping_bag_outlined,
                'My Orders',
                () => Get.to(() => const MyOrdersScreen()),
              ),
            ]),

            // ─── Account ────────────────────────────────────────────────
            _menuSection(context, isDark, 'Account', [
              _TileData(
                Icons.person_outline,
                'Edit Profile',
                () => Get.to(() => const EditProfileScreen()),
              ),
              _TileData(
                Icons.notifications_outlined,
                'Notifications',
                () => Get.to(() => const NotificationsScreen()),
              ),
            ]),

            // ─── Support ────────────────────────────────────────────────
            _menuSection(context, isDark, 'Support', [
              _TileData(
                Icons.help_outline,
                'Help Center',
                () => Get.to(() => const HelpCenterScreen()),
              ),
              _TileData(
                Icons.privacy_tip_outlined,
                'Privacy Policy',
                () => Get.to(
                  () => const PrivacyPolicyScreen(isPrivacyPolicy: true),
                ),
              ),
              _TileData(
                Icons.description_outlined,
                'Terms of Service',
                () => Get.to(
                  () => const PrivacyPolicyScreen(isPrivacyPolicy: false),
                ),
              ),
            ]),

            // ─── Logout ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: BorderSide(color: Colors.red.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.logout),
                  label: Text(
                    'Logout',
                    style: AppTextstyle.withColor(
                      AppTextstyle.buttonmedium,
                      Colors.red,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, bool isDark, String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: AppTextstyle.withColor(
            AppTextstyle.withWeight(AppTextstyle.h2, FontWeight.bold),
            Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextstyle.withColor(
            AppTextstyle.bodysmall,
            isDark ? Colors.grey[400]! : Colors.grey[600]!,
          ),
        ),
      ],
    );
  }

  Widget _vDivider(bool isDark) => Container(
    height: 36,
    width: 1,
    color: isDark ? Colors.grey[700] : Colors.grey[300],
  );

  Widget _menuSection(
    BuildContext context,
    bool isDark,
    String title,
    List<_TileData> tiles,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              title,
              style: AppTextstyle.withColor(
                AppTextstyle.withWeight(
                  AppTextstyle.bodysmall,
                  FontWeight.w600,
                ),
                isDark ? Colors.grey[400]! : Colors.grey[500]!,
              ),
            ),
          ),
          ...tiles.map(
            (t) => Column(
              children: [
                ListTile(
                  onTap: t.onTap,
                  leading: Icon(
                    t.icon,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                  title: Text(
                    t.label,
                    style: AppTextstyle.withColor(
                      AppTextstyle.bodymedium,
                      isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: isDark ? Colors.grey[500] : Colors.grey[400],
                  ),
                ),
                if (tiles.last != t)
                  Divider(
                    height: 1,
                    indent: 56,
                    color: isDark ? Colors.grey[800] : Colors.grey[200],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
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
              await Get.find<AuthController>().signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _TileData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _TileData(this.icon, this.label, this.onTap);
}
