import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../bloc/navigation/navigation_cubit.dart';

class SideMenuDrawer extends StatelessWidget {
  const SideMenuDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.bgPage,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24.0),
          bottomRight: Radius.circular(24.0),
        ),
      ),
      child: Column(
        children: [
          // Drawer Header info
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24.0,
              left: 20.0,
              right: 20.0,
              bottom: 24.0,
            ),
            child: Row(
              children: [
                Container(
                  width: 56.0,
                  height: 56.0,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text('👨', style: TextStyle(fontSize: 32.0)),
                  ),
                ),
                const SizedBox(width: 12.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kawsar', style: AppTextStyles.bodyBold.copyWith(fontSize: 15.0)),
                    const SizedBox(height: 2.0),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        context.read<NavigationCubit>().navigateTo('edit_profile');
                      },
                      child: Text(
                        'Edit profile',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.brandPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),

          // Menu list items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              children: [
                _buildMenuItem(context, '👤', 'My Profile', 'my_profile'),
                _buildMenuItem(context, '⚡', 'Boosts & Coins', 'boosts_coins'),
                _buildMenuItem(context, '💎', 'Premium', 'premium'),
                _buildMenuItem(context, '⚙️', 'Preferences', 'preferences'),
                _buildMenuItem(context, '🔒', 'Privacy & Safety', 'privacy_safety'),
                _buildMenuItem(context, '❓', 'Help & Support', 'help_support'),
                _buildMenuItem(context, '🛠️', 'Settings', 'settings'),
                const SizedBox(height: 16.0),
                _buildMenuItem(context, '🚪', 'Logout', '', isLogout: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, String emoji, String label, String screenName, {bool isLogout = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.pop(context);
        if (isLogout) {
          context.read<NavigationCubit>().navigateTo('splash');
        } else {
          context.read<NavigationCubit>().navigateTo(screenName);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13.0, horizontal: 4.0),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18.0)),
            const SizedBox(width: 14.0),
            Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontSize: 14.0,
                fontWeight: FontWeight.w500,
                color: isLogout ? AppColors.accentRed : AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            if (!isLogout)
              const Icon(Icons.chevron_right, size: 16.0, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
