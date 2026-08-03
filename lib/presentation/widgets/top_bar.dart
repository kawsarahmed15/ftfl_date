import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/text_styles.dart';

class TopBar extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onFilterTap;
  final VoidCallback onBoostTap;
  final VoidCallback onDailyTap;

  const TopBar({
    super.key,
    required this.onMenuTap,
    required this.onNotificationsTap,
    required this.onFilterTap,
    required this.onBoostTap,
    required this.onDailyTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.0,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      color: AppColors.bgPage,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Hamburger Menu (44x44)
          _buildIconButton(
            icon: Icons.menu,
            onPressed: onMenuTap,
            size: 44.0,
            iconSize: 22.0,
          ),
          
          // Center Daily Swipes pill
          GestureDetector(
            onTap: onDailyTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 9.0),
              decoration: BoxDecoration(
                color: const Color(0xFF282828),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7.0,
                    height: 7.0,
                    decoration: const BoxDecoration(
                      color: AppColors.brandPrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7.0),
                  Text(
                    'Daily 25',
                    style: AppTextStyles.bodyBold.copyWith(
                      fontSize: 14.0,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right Actions row
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Boost Button
              _buildIconButton(
                icon: Icons.flash_on,
                onPressed: onBoostTap,
                size: 40.0,
                iconSize: 20.0,
              ),
              const SizedBox(width: AppSpacing.s),
              
              // Filter Button
              _buildIconButton(
                icon: Icons.tune,
                onPressed: onFilterTap,
                size: 40.0,
                iconSize: 20.0,
              ),
              const SizedBox(width: AppSpacing.s),
              
              // Notifications Button with badge
              Stack(
                children: [
                  _buildIconButton(
                    icon: Icons.notifications_none,
                    onPressed: onNotificationsTap,
                    size: 40.0,
                    iconSize: 20.0,
                  ),
                  Positioned(
                    top: 2.0,
                    right: 2.0,
                    child: Container(
                      width: 9.0,
                      height: 9.0,
                      decoration: BoxDecoration(
                        color: AppColors.accentRed,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.bgPage, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required double size,
    required double iconSize,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6.0,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.textPrimary),
        iconSize: iconSize,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
      ),
    );
  }
}
