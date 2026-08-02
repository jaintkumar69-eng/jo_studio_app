import 'package:ecommerce_app/screen/auth%20flow/signin_screen.dart';
import 'package:ecommerce_app/widgets/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../utils/app_textstyle.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotif = true;
  bool _emailNotif = false;
  bool _orderUpdates = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = Get.find<AuthController>();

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
          'Settings',
          style: AppTextstyle.withColor(
            AppTextstyle.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Appearance
            _section(context, isDark, 'Appearance', [
              GetBuilder<ThemeController>(
                builder: (tc) => _switchTile(
                  context,
                  isDark,
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  subtitle: 'Switch app theme',
                  value: tc.isDarkMode,
                  onChanged: (_) => tc.toggleTheme(),
                ),
              ),
            ]),

            // Notifications
            _section(context, isDark, 'Notifications', [
              _switchTile(
                context,
                isDark,
                icon: Icons.notifications_outlined,
                title: 'Push Notifications',
                subtitle: 'Receive alerts on device',
                value: _pushNotif,
                onChanged: (v) => setState(() => _pushNotif = v),
              ),
              _divider(isDark),
              _switchTile(
                context,
                isDark,
                icon: Icons.email_outlined,
                title: 'Email Notifications',
                subtitle: 'Receive updates via email',
                value: _emailNotif,
                onChanged: (v) => setState(() => _emailNotif = v),
              ),
              _divider(isDark),
              _switchTile(
                context,
                isDark,
                icon: Icons.local_shipping_outlined,
                title: 'Order Updates',
                subtitle: 'Track your order status',
                value: _orderUpdates,
                onChanged: (v) => setState(() => _orderUpdates = v),
              ),
            ]),

            // Security
            _section(context, isDark, 'Security', [
              _arrowTile(
                context,
                isDark,
                icon: Icons.lock_outline,
                title: 'Change Password',
                subtitle: 'Update your password',
                onTap: () => _showChangePassword(context, auth),
              ),
            ]),

            // Danger Zone
            _section(context, isDark, 'Account', [
              _arrowTile(
                context,
                isDark,
                icon: Icons.logout,
                title: 'Logout',
                subtitle: 'Sign out of this device',
                iconColor: Colors.orange,
                onTap: () async {
                  Get.back();
                  await auth.signOut();
                },
              ),
              _divider(isDark),
              _arrowTile(
                context,
                isDark,
                icon: Icons.delete_forever_outlined,
                title: 'Delete Account',
                subtitle: 'Permanently remove account',
                iconColor: Colors.red,
                titleColor: Colors.red,
                onTap: () => _showDeleteAccount(context, auth),
              ),
            ]),

            const SizedBox(height: 24),
            Text(
              'Version 1.0.0',
              style: AppTextstyle.withColor(
                AppTextstyle.bodysmall,
                isDark ? Colors.grey[600]! : Colors.grey[400]!,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showChangePassword(BuildContext context, AuthController auth) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextfield(
              label: 'Current Password',
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              controller: currentCtrl,
            ),
            const SizedBox(height: 12),
            CustomTextfield(
              label: 'New Password',
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              controller: newCtrl,
            ),
            const SizedBox(height: 12),
            CustomTextfield(
              label: 'Confirm New Password',
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              controller: confirmCtrl,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          Obx(
            () => ElevatedButton(
              onPressed: auth.isLoading.value
                  ? null
                  : () async {
                      if (newCtrl.text != confirmCtrl.text) {
                        Get.snackbar(
                          'Error',
                          'Passwords do not match',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }
                      if (newCtrl.text.length < 6) {
                        Get.snackbar(
                          'Error',
                          'Minimum 6 characters',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }
                      final ok = await auth.changePassword(
                        currentPassword: currentCtrl.text,
                        newPassword: newCtrl.text,
                      );
                      if (ok) Get.back();
                    },
              child: auth.isLoading.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Update'),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccount(BuildContext context, AuthController auth) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Account'),
        content: const Text(
          'This action is permanent and cannot be undone. All your data will be deleted.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await auth.signOut();
              Get.offAll(() => SignInScreen());
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context,
    bool isDark,
    String title,
    List<Widget> children,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
          ...children,
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _switchTile(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(
        icon,
        color: isDark ? Colors.grey[300] : Colors.grey[700],
      ),
      title: Text(
        title,
        style: AppTextstyle.withColor(
          AppTextstyle.bodymedium,
          isDark ? Colors.white : Colors.black,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextstyle.withColor(
          AppTextstyle.bodysmall,
          isDark ? Colors.grey[500]! : Colors.grey[600]!,
        ),
      ),
      value: value,
      activeColor: Theme.of(context).primaryColor,
      onChanged: onChanged,
    );
  }

  Widget _arrowTile(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: iconColor ?? (isDark ? Colors.grey[300] : Colors.grey[700]),
      ),
      title: Text(
        title,
        style: AppTextstyle.withColor(
          AppTextstyle.bodymedium,
          titleColor ?? (isDark ? Colors.white : Colors.black),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextstyle.withColor(
          AppTextstyle.bodysmall,
          isDark ? Colors.grey[500]! : Colors.grey[600]!,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: isDark ? Colors.grey[500] : Colors.grey[400],
      ),
    );
  }

  Widget _divider(bool isDark) => Divider(
    height: 1,
    indent: 56,
    color: isDark ? Colors.grey[800] : Colors.grey[200],
  );
}
