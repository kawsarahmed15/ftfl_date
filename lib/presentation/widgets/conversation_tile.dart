import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/app_gradients.dart';
import '../../domain/entity/user_entity.dart';

class ConversationTile extends StatelessWidget {
  final UserEntity user;
  final String lastMessage;
  final String timeString;
  final int unreadCount;
  final bool isTyping;
  final VoidCallback onTap;

  const ConversationTile({
    super.key,
    required this.user,
    required this.lastMessage,
    required this.timeString,
    required this.unreadCount,
    required this.isTyping,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Generate relationship progress metrics based on index
    final double progressRatio = ((user.index * 7 + 12) % 100) / 100.0;
    final int progressPoints = ((user.index * 7 + 12) % 25);
    final String milestoneLabel = user.index % 2 == 0 
        ? "🎁 Gift unlocked" 
        : "$progressPoints/25 · Deadline 14h ⏰";

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar with online status dot
                Stack(
                  children: [
                    ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: user.photoThumb,
                        width: 52.0,
                        height: 52.0,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (user.isOnline)
                      Positioned(
                        bottom: 1.0,
                        right: 1.0,
                        child: Container(
                          width: 12.0,
                          height: 12.0,
                          decoration: BoxDecoration(
                            color: AppColors.accentGreen,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.0),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12.0),

                // Conversation Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${user.firstName}, ${user.age}',
                                style: AppTextStyles.bodyBold.copyWith(fontSize: 14.5),
                              ),
                              const SizedBox(width: 6.0),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDEAF0),
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Text(
                                  '${user.matchPercentage}% Match',
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.brandPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            ],
                          ),
                          Text(timeString, style: AppTextStyles.caption.copyWith(fontSize: 11.0)),
                        ],
                      ),
                      const SizedBox(height: 2.0),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isTyping ? 'Typing...' : lastMessage,
                              style: AppTextStyles.body.copyWith(
                                fontSize: 12.5,
                                color: isTyping ? AppColors.brandPrimary : AppColors.textSecondary,
                                fontStyle: isTyping ? FontStyle.italic : null,
                                fontWeight: isTyping ? FontWeight.w600 : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (unreadCount > 0)
                            Container(
                              constraints: const BoxConstraints(minWidth: 18.0),
                              height: 18.0,
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              decoration: const BoxDecoration(
                                color: AppColors.accentRed,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
            
            // Gamified relationship progress bar
            const SizedBox(height: 8.0),
            Row(
              children: [
                const SizedBox(width: 64.0), // Align with info
                Expanded(
                  child: Container(
                    height: 4.0,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: progressRatio,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppGradients.brandGradient,
                          borderRadius: BorderRadius.circular(2.0),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                Text(
                  milestoneLabel,
                  style: AppTextStyles.caption.copyWith(fontSize: 9.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Divider(color: AppColors.divider, height: 1.0),
          ],
        ),
      ),
    );
  }
}
