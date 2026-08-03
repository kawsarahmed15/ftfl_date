import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/text_styles.dart';
import '../../domain/entity/user_entity.dart';

class ProfileCard extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onRoseTap;
  final VoidCallback onUndoTap;
  final VoidCallback onInfoTap;
  final VoidCallback? onCardTap;
  final double? borderRadius;

  const ProfileCard({
    super.key,
    required this.user,
    required this.onRoseTap,
    required this.onUndoTap,
    required this.onInfoTap,
    this.onCardTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final double activeRadius = borderRadius ?? AppRadius.photoCard;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgPage,
        borderRadius: BorderRadius.circular(activeRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 24.0,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(activeRadius),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Main Photo Card block (matches original card aspect viewport)
                  GestureDetector(
                    onTap: onCardTap,
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      height: constraints.maxHeight,
                      width: constraints.maxWidth,
                      child: Stack(
                        children: [
                          // Main Profile Image
                           Positioned.fill(
                            child: CachedNetworkImage(
                              imageUrl: user.photoLarge,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: const Color(0xFFE9E2D8),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => CachedNetworkImage(
                                imageUrl: user.apiPhotoLarge,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  color: const Color(0xFFE9E2D8),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: const Color(0xFFE9E2D8),
                                  child: Icon(Icons.broken_image, size: 40.0, color: AppColors.textSecondary),
                                ),
                              ),
                            ),
                          ),

                          // Bottom Gradient Overlay Scrim
                          Positioned.fill(
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: AppGradients.cardScrim,
                              ),
                            ),
                          ),

                          // Top Controls (Undo, More Info)
                          Positioned(
                            top: 14.0,
                            left: 14.0,
                            right: 14.0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildTopBtn(
                                  icon: Icons.undo,
                                  onTap: onUndoTap,
                                ),
                                _buildTopBtn(
                                  icon: Icons.more_vert,
                                  onTap: onInfoTap,
                                ),
                              ],
                            ),
                          ),

                          // Main Information Overlay (Name, Badges, Meta Lines)
                          Positioned(
                            bottom: 16.0,
                            left: 16.0,
                            right: 70.0, // Space for the floating rose button
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Badge chips (Match, Trust, Reply)
                                Wrap(
                                  spacing: 6.0,
                                  runSpacing: 6.0,
                                  children: [
                                    _buildBadgeChip(AppColors.accentBlue, '${user.matchPercentage}% Match'),
                                    _buildBadgeChip(AppColors.accentGreen, '${user.trustPercentage}% Trust'),
                                    _buildBadgeChip(AppColors.accentGold, '~${user.replyTimeMin}m Reply'),
                                  ],
                                ),
                                const SizedBox(height: 10.0),

                                // Name and Verified Checkmark
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${user.firstName}, ${user.age}',
                                        style: AppTextStyles.display.copyWith(color: Colors.white),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (user.isVerified) ...[
                                      const SizedBox(width: 6.0),
                                      Container(
                                        width: 17.0,
                                        height: 17.0,
                                        decoration: const BoxDecoration(
                                          color: AppColors.brandPrimary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Center(
                                          child: Icon(Icons.check, size: 10.0, color: Colors.white),
                                        ),
                                      ),
                                    ]
                                  ],
                                ),
                                const SizedBox(height: 6.0),

                                // Meta lines: location, job, goal
                                _buildMetaLine(Icons.location_on_outlined, '${user.neighborhood}, ${user.city} · ${user.distanceKm} km away'),
                                _buildMetaLine(Icons.work_outline, '${user.jobTitle} · ${user.height}'),
                                _buildMetaLine(Icons.favorite_border, user.relationshipGoal),
                              ],
                            ),
                          ),

                          // Floating "rose" button (bottom-right overlap)
                          Positioned(
                            bottom: 14.0,
                            right: 14.0,
                            child: GestureDetector(
                              onTap: onRoseTap,
                              child: Container(
                                width: 52.0,
                                height: 52.0,
                                decoration: BoxDecoration(
                                  color: AppColors.bgCard,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0x40000000),
                                      blurRadius: 12.0,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    '🌹',
                                    style: TextStyle(fontSize: 24.0),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Profile details below the fold (scroll down on the card to reveal)
                  Container(
                    color: AppColors.bgCard,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailSectionTitle('About'),
                        const SizedBox(height: 6.0),
                        Text(
                          user.about,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 13.5,
                            height: 1.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 20.0),

                        _buildDetailSectionTitle('The Basics'),
                        const SizedBox(height: 8.0),
                        _buildDetailBasicsCard(),
                        const SizedBox(height: 20.0),

                        _buildDetailSectionTitle('Career'),
                        const SizedBox(height: 8.0),
                        _buildDetailCareerCard(),
                        const SizedBox(height: 20.0),

                        _buildDetailQuoteCard('HER BIG DREAM', user.dream),
                        const SizedBox(height: 12.0),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.0,
        height: 44.0,
        decoration: BoxDecoration(
          color: AppColors.bgCard.withValues(alpha: 0.8),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 22.0),
      ),
    );
  }

  Widget _buildBadgeChip(Color color, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: AppColors.bgDark.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7.0,
            height: 7.0,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5.0),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3.0),
      child: Row(
        children: [
          Icon(icon, size: 14.0, color: Colors.white.withValues(alpha: 0.9)),
          const SizedBox(width: 6.0),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.95),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSectionTitle(String text) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.eyebrow.copyWith(
        fontSize: 10.5,
        color: AppColors.brandPrimary,
      ),
    );
  }

  Widget _buildDetailBasicsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          _buildDetailInfoRow(Icons.calendar_today, 'Age', '${user.age} years old'),
          _buildDetailInfoRow(Icons.height, 'Height', user.height),
          _buildDetailInfoRow(Icons.home_outlined, 'Lives in', '${user.neighborhood}, ${user.city}'),
          _buildDetailInfoRow(Icons.favorite_outline, 'Love Language', 'Compliment'),
          _buildDetailInfoRow(Icons.star_outline, 'Zodiac', user.zodiacName),
        ],
      ),
    );
  }

  Widget _buildDetailCareerCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          _buildDetailInfoRow(Icons.school_outlined, 'Education', user.educationSchool),
          _buildDetailInfoRow(Icons.work_outline, 'Work as', user.jobTitle),
          _buildDetailInfoRow(Icons.workspace_premium_outlined, 'Work style', user.workStyle),
          _buildDetailInfoRow(Icons.trending_up, 'Ambition level', user.ambition),
        ],
      ),
    );
  }

  Widget _buildDetailInfoRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.dividerOnWhite)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.brandPrimary, size: 16),
              const SizedBox(width: 8.0),
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: AppTextStyles.bodyBold.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailQuoteCard(String eyebrow, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: AppTextStyles.eyebrow.copyWith(fontSize: 9.5, color: AppColors.brandPrimary),
          ),
          const SizedBox(height: 6.0),
          Text(
            text,
            style: AppTextStyles.bodyBold.copyWith(
              fontSize: 13.5,
              height: 1.4,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
