import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/app_gradients.dart';

class NotificationTile extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String message;
  final String? quoteText;
  final String timeAgo;
  final String? actionText;
  final String? badgeEmoji;
  final bool isUnread;
  final bool isSystemIcon;
  final VoidCallback? onActionPressed;

  const NotificationTile({
    super.key,
    this.imageUrl,
    required this.title,
    required this.message,
    this.quoteText,
    required this.timeAgo,
    this.actionText,
    this.badgeEmoji,
    required this.isUnread,
    this.isSystemIcon = false,
    this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8.0,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image / Avatar / Icon area
              if (isSystemIcon)
                Container(
                  width: 44.0,
                  height: 44.0,
                  decoration: BoxDecoration(
                    color: AppColors.isDarkMode ? Colors.orange.shade900.withValues(alpha: 0.3) : const Color(0xFFFDE9D8),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: const Center(
                    child: Text('📅', style: TextStyle(fontSize: 18.0)),
                  ),
                )
              else if (imageUrl != null)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: imageUrl!,
                        width: 44.0,
                        height: 44.0,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (badgeEmoji != null)
                      Positioned(
                        bottom: -3.0,
                        right: -3.0,
                        child: Container(
                          width: 19.0,
                          height: 19.0,
                          decoration: BoxDecoration(
                            color: AppColors.bgCard,
                            shape: BoxShape.circle,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x26000000),
                                blurRadius: 3.0,
                                offset: Offset(0, 1),
                              )
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(badgeEmoji!, style: const TextStyle(fontSize: 10.0)),
                        ),
                      ),
                  ],
                ),
              const SizedBox(width: 11.0),

              // Content Body
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: AppTextStyles.body.copyWith(fontSize: 13.0),
                        children: [
                          TextSpan(
                            text: title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: ' '),
                          TextSpan(text: message),
                        ],
                      ),
                    ),
                    if (quoteText != null) ...[
                      const SizedBox(height: 3.0),
                      Text(
                        '"$quoteText"',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 12.0,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4.0),
                    Text(
                      timeAgo,
                      style: AppTextStyles.caption.copyWith(fontSize: 10.5, color: Colors.grey.shade400),
                    ),
                    if (actionText != null) ...[
                      const SizedBox(height: 8.0),
                      GestureDetector(
                        onTap: onActionPressed,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 7.0),
                          decoration: BoxDecoration(
                            gradient: AppGradients.brandGradient,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            actionText!,
                            style: AppTextStyles.button.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // Unread Dot
          if (isUnread)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 8.0,
                height: 8.0,
                decoration: const BoxDecoration(
                  color: AppColors.accentRed,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
