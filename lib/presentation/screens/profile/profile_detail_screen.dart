import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../domain/entity/user_entity.dart';
import '../../bloc/navigation/navigation_cubit.dart';
import '../../bloc/compliment/compliment_cubit.dart';
import '../../bloc/chat/chat_cubit.dart';
import '../../widgets/compliment_sheet.dart';

class ProfileDetailScreen extends StatelessWidget {
  final UserEntity user;

  const ProfileDetailScreen({super.key, required this.user});

  void _openComplimentSheet(BuildContext context, String section) {
    context.read<ComplimentCubit>().openComplimentSheet(section);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bContext) {
        return BlocProvider.value(
          value: context.read<ComplimentCubit>(),
          child: ComplimentSheet(
            sectionName: section,
            onTryIdeasTap: () {
              Navigator.pop(context);
              context.read<NavigationCubit>().navigateTo('compliment_ideas', arguments: user);
            },
            onSend: (text, isRose) {
              Navigator.pop(context);
              
              // Add mock notification & trigger navigation
              context.read<ChatCubit>().markAsRead(user.id);
              if (isRose) {
                context.read<ChatCubit>().sendRoseGift(user.id);
              }
              context.read<ChatCubit>().sendMessage(user.id, text);
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🌹 Rose + 💬 Comment sent! Opening chat…'),
                  backgroundColor: AppColors.brandPrimary,
                  duration: Duration(milliseconds: 1500),
                ),
              );

              final navCubit = context.read<NavigationCubit>();
              Future.delayed(const Duration(milliseconds: 1600), () {
                navCubit.navigateTo('chat_conversation', arguments: user);
              });
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Parallax Image Header
          SliverAppBar(
            expandedHeight: 320.0,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: () => context.read<NavigationCubit>().goBack(),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  width: 40.0,
                  height: 40.0,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.more_horiz, color: AppColors.textPrimary),
                ),
              )
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                   CachedNetworkImage(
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
                  Container(
                    decoration: const BoxDecoration(
                      gradient: AppGradients.cardScrim,
                    ),
                  ),
                  Positioned(
                    bottom: 30,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${user.firstName}, ${user.age}',
                          style: AppTextStyles.display.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          '📍 ${user.neighborhood}, ${user.city} · ${user.distanceKm} km away',
                          style: AppTextStyles.body.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Detail Content Sheet
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgPage,
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.contentCard)),
              ),
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges list
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildChip(AppColors.accentBlue, '${user.matchPercentage}% Match'),
                        const SizedBox(width: 8),
                        _buildChip(AppColors.accentGreen, '${user.trustPercentage}% Trust'),
                        const SizedBox(width: 8),
                        _buildChip(AppColors.accentGold, '~${user.replyTimeMin}m Replies'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22.0),

                  // About Section
                  _buildSectionHeader('About', () => _openComplimentSheet(context, 'About')),
                  Text(user.about, style: AppTextStyles.body.copyWith(fontSize: 14.5, height: 1.55)),
                  const SizedBox(height: 22.0),

                  // Basics card
                  _buildSectionEyebrow('THE BASICS'),
                  _buildBasicsCard(),
                  const SizedBox(height: 22.0),

                  // Video Intro Card
                  _buildSectionEyebrow('VIDEO INTRO'),
                  _buildVideoCard(),
                  const SizedBox(height: 22.0),

                  // Career Info Card
                  _buildSectionEyebrow('CAREER'),
                  _buildCareerCard(),
                  const SizedBox(height: 22.0),

                  // Hobbies Section
                  _buildSectionEyebrow('INTERESTS & HOBBIES'),
                  _buildHobbiesWrap(),
                  const SizedBox(height: 22.0),

                  // Quotes segment
                  _buildQuoteCard(
                    eyebrow: 'HER BIG DREAM',
                    text: user.dream,
                    onCompliment: () => _openComplimentSheet(context, 'Her Big Dream'),
                  ),
                  const SizedBox(height: 22.0),

                  // End gradient card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      gradient: AppGradients.brandGradient,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Text(
                      'No pressure, no timelines — just looking for the right person to build something real with.',
                      style: AppTextStyles.body.copyWith(
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 80.0),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildChip(Color color, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(text, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onCompliment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSectionEyebrow(title),
          GestureDetector(
            onTap: onCompliment,
            child: Container(
              width: 34.0,
              height: 34.0,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 8.0, offset: Offset(0, 3))],
              ),
              child: const Center(child: Text('🌹', style: TextStyle(fontSize: 15.0))),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSectionEyebrow(String text) {
    return Text(text.toUpperCase(), style: AppTextStyles.eyebrow);
  }

  Widget _buildBasicsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18.0),
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.calendar_today, 'Age', '${user.age} years old', user.dob),
          _buildInfoRow(Icons.height, 'Height', user.height, ''),
          _buildInfoRow(Icons.home_outlined, 'Lives in', user.neighborhood, '${user.city}, ${user.state}'),
          _buildInfoRow(Icons.favorite_outline, 'Love Language', 'Compliment', 'Words of affirmation'),
          _buildInfoRow(Icons.church_outlined, 'Religion', user.religion, ''),
          _buildInfoRow(Icons.star_outline, 'Zodiac', user.zodiacName, user.zodiacTraits),
          _buildInfoRow(Icons.translate, 'Mother tongue', user.motherTongue, ''),
        ],
      ),
    );
  }

  Widget _buildCareerCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18.0),
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.school_outlined, 'Education', user.educationSchool, user.educationDegree),
          _buildInfoRow(Icons.work_outline, 'Work as', user.jobTitle, ''),
          _buildInfoRow(Icons.workspace_premium_outlined, 'Work style', user.workStyle, ''),
          _buildInfoRow(Icons.trending_up, 'Ambition level', user.ambition, ''),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, String subValue) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.dividerOnWhite)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.brandPrimary, size: 18),
              const SizedBox(width: 12.0),
              Text(label, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: AppTextStyles.bodyBold.copyWith(fontSize: 13.5)),
              if (subValue.isNotEmpty)
                Text(subValue, style: AppTextStyles.caption.copyWith(fontSize: 11.0)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildVideoCard() {
    return Container(
      height: 200.0,
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(20.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CachedNetworkImage(
            imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=1000&auto=format&fit=crop&q=80',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(
            width: 54.0,
            height: 54.0,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.play_arrow, color: AppColors.brandPrimary, size: 24),
          ),
          Positioned(
            left: 12,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: const Text(
                'Video intro · 0:28',
                style: TextStyle(color: Colors.white, fontSize: 12.0, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildHobbiesWrap() {
    final List<String> hobbies = [
      '✈️ Travel',
      '☕ Coffee',
      '⛰️ Trekking',
      '📖 Books',
      '🧘 Yoga',
      '🎵 Indie music',
      '❤️ Cooking',
      '📷 Photography'
    ];
    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children: hobbies.map((hobby) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 9.0),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            border: Border.all(color: AppColors.divider),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(hobby, style: AppTextStyles.bodyBold.copyWith(fontSize: 13.0)),
        );
      }).toList(),
    );
  }

  Widget _buildQuoteCard({
    required String eyebrow,
    required String text,
    required VoidCallback onCompliment,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow.toUpperCase(), style: AppTextStyles.eyebrow),
              const SizedBox(height: 6.0),
              Padding(
                padding: const EdgeInsets.only(right: 32.0),
                child: Text(
                  text,
                  style: AppTextStyles.bodyBold.copyWith(fontSize: 15.5, height: 1.4),
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            child: GestureDetector(
              onTap: onCompliment,
              child: Container(
                width: 34.0,
                height: 34.0,
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(color: Color(0x1F000000), blurRadius: 8.0, offset: Offset(0, 3)),
                  ],
                ),
                child: const Center(child: Text('🌹', style: TextStyle(fontSize: 15.0))),
              ),
            ),
          )
        ],
      ),
    );
  }
}
