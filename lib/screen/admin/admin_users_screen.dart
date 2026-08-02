import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/user_model.dart';
import '../../utils/app_textstyle.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Users',
            style: AppTextstyle.withColor(
                AppTextstyle.h3, isDark ? Colors.white : Colors.black)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline,
                      size: 72,
                      color: isDark ? Colors.grey[600] : Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No users registered',
                      style: AppTextstyle.withColor(AppTextstyle.h3,
                          isDark ? Colors.white : Colors.black)),
                ],
              ),
            );
          }

          final users = snapshot.data!.docs
              .map(UserModel.fromFirestore)
              .toList();

          return Column(
            children: [
              // Stats bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Theme.of(context).primaryColor.withOpacity(0.07),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _stat(context, isDark, '${users.length}', 'Total Users'),
                    _vDiv(isDark),
                    _stat(context, isDark,
                        '${users.where((u) => u.isAdmin).length}', 'Admins'),
                    _vDiv(isDark),
                    _stat(context, isDark,
                        '${users.where((u) => !u.isAdmin).length}', 'Customers'),
                  ],
                ),
              ),

              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) =>
                      _userTile(context, isDark, users[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _userTile(BuildContext context, bool isDark, UserModel user) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.15)
                    : Colors.grey.withOpacity(0.08),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ]),
      child: Row(children: [
        // Avatar
        CircleAvatar(
          radius: 24,
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.15),
          child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
            style: AppTextstyle.withColor(
                AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                Theme.of(context).primaryColor),
          ),
        ),
        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(user.name,
                    style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(AppTextstyle.bodymedium, FontWeight.w600),
                        isDark ? Colors.white : Colors.black)),
                const SizedBox(width: 8),
                if (user.isAdmin)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.purple.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text('Admin',
                        style: AppTextstyle.withColor(
                            AppTextstyle.bodysmall, Colors.purple)),
                  ),
              ]),
              const SizedBox(height: 2),
              Text(user.email,
                  style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                      isDark ? Colors.grey[400]! : Colors.grey[600]!)),
              if (user.phone.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(user.phone,
                    style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                        isDark ? Colors.grey[500]! : Colors.grey[500]!)),
              ],
            ],
          ),
        ),

        // Role toggle action
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert,
              color: isDark ? Colors.grey[400] : Colors.grey[600]),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (v) async {
            if (v == 'toggle_role') {
              final newRole = user.isAdmin ? 'user' : 'admin';
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .update({'role': newRole});
              Get.snackbar('Updated',
                  '${user.name} is now a ${newRole == 'admin' ? 'Admin' : 'Customer'}',
                  snackPosition: SnackPosition.BOTTOM);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'toggle_role',
              child: Row(children: [
                Icon(user.isAdmin ? Icons.person_outline : Icons.admin_panel_settings_outlined,
                    size: 18),
                const SizedBox(width: 8),
                Text(user.isAdmin ? 'Make Customer' : 'Make Admin'),
              ]),
            ),
          ],
        ),
      ]),
    );
  }

  Widget _stat(BuildContext context, bool isDark, String v, String l) =>
      Column(children: [
        Text(v,
            style: AppTextstyle.withColor(
                AppTextstyle.withWeight(AppTextstyle.h2, FontWeight.bold),
                Theme.of(context).primaryColor)),
        Text(l,
            style: AppTextstyle.withColor(AppTextstyle.bodysmall,
                isDark ? Colors.grey[400]! : Colors.grey[600]!)),
      ]);

  Widget _vDiv(bool isDark) => Container(
      height: 32, width: 1, color: isDark ? Colors.grey[700] : Colors.grey[300]);
}
