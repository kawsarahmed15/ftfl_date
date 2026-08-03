import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_gradients.dart';
import '../../bloc/navigation/navigation_cubit.dart';
import '../../bloc/home/home_bloc.dart';
import '../../bloc/chat/chat_cubit.dart';
import '../../../domain/entity/user_entity.dart';

class DateNowScreen extends StatefulWidget {
  const DateNowScreen({super.key});

  @override
  State<DateNowScreen> createState() => _DateNowScreenState();
}

class _DateNowScreenState extends State<DateNowScreen> {
  String _selectedTab = 'Today';
  bool _showPlan = false;

  void _triggerToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.brandPrimary,
        duration: const Duration(milliseconds: 1000),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      style: AppTextStyles.h1,
                      children: [
                        TextSpan(text: 'Date ', style: TextStyle(color: AppColors.textPrimary)),
                        TextSpan(text: 'Now', style: TextStyle(color: AppColors.brandPrimary)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _triggerToast('My plans opened'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 9.0),
                      decoration: BoxDecoration(
                        gradient: AppGradients.brandGradient,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 12.0, color: Colors.white),
                          const SizedBox(width: 6.0),
                          Text('My Plans', style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 6.0),
                          Container(
                            width: 17.0,
                            height: 17.0,
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            alignment: Alignment.center,
                            child: const Text('2', style: TextStyle(color: AppColors.brandPrimary, fontSize: 10.0, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),

            // Plan tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  _buildTab('Today'),
                  const SizedBox(width: 8.0),
                  _buildTab('Tomorrow'),
                  const SizedBox(width: 8.0),
                  _buildTab('Weekend'),
                ],
              ),
            ),
            const SizedBox(height: 14.0),

            // Body content
            Expanded(
              child: _showPlan ? _buildPlanCard() : _buildEmptyState(),
            ),

            // Footer
            if (_showPlan)
              Padding(
                padding: EdgeInsets.only(
                  left: 16.0,
                  right: 16.0,
                  top: 12.0,
                  bottom: MediaQuery.of(context).padding.bottom + 12.0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _showPlan = false;
                          });
                          _triggerToast('Skipped');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.divider, width: 1.5),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '✕ Skip',
                            style: AppTextStyles.bodyBold.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: () {
                          final homeState = context.read<HomeBloc>().state;
                          final activeUser = homeState.status == HomeStatus.loaded && homeState.users.isNotEmpty
                              ? homeState.users[homeState.currentIndex % homeState.users.length]
                              : null;

                          _triggerToast('📅 Date request sent! Opening chat…');
                          
                          if (activeUser != null) {
                            final chatCubit = context.read<ChatCubit>();
                            final navCubit = context.read<NavigationCubit>();
                            Future.delayed(const Duration(milliseconds: 1500), () {
                              chatCubit.markAsRead(activeUser.id);
                              chatCubit.sendMessage(
                                activeUser.id,
                                "Hey! I just requested a date plan for Today: 'Pasta & Honest Chats' at Blue Tokai 🍝 Let's meet up!",
                              );
                              navCubit.navigateTo('chat_conversation', arguments: activeUser);
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          decoration: BoxDecoration(
                            gradient: AppGradients.brandGradient,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '📅 Request Date',
                            style: AppTextStyles.button.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label) {
    final isActive = _selectedTab == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = label;
            // Toggling shows the date plan card
            _showPlan = true;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFFDEAF0) : Colors.white,
            border: Border.all(color: isActive ? AppColors.brandPrimary : AppColors.divider, width: 1.5),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.bodyBold.copyWith(
              fontSize: 13.0,
              color: isActive ? AppColors.brandPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎟️', style: TextStyle(fontSize: 44.0)),
            const SizedBox(height: AppSpacing.m),
            Text('No active date invites today', style: AppTextStyles.h2),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Tap Tomorrow or Weekend to check available plans, or try refresh.',
              style: AppTextStyles.caption.copyWith(fontSize: 13.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard() {
    final homeState = context.read<HomeBloc>().state;
    // Get current user or mock fallback
    final UserEntity user = homeState.status == HomeStatus.loaded && homeState.users.isNotEmpty
        ? homeState.users[homeState.currentIndex % homeState.users.length]
        : UserEntity.fromSeeded(
            id: 'mock_date',
            index: 99,
            firstName: 'Aanya',
            lastName: 'Sharma',
            age: 25,
            photoLarge: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=1000&auto=format&fit=crop&q=80',
            photoMedium: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=500&auto=format&fit=crop&q=80',
            photoThumb: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&auto=format&fit=crop&q=80',
            city: 'Pune',
            state: 'MH',
            registeredAge: 4,
            dobStr: '19 Feb 1999',
            gender: 'female',
          );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 24.0, offset: Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background photo (Venue/Food style)
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl: 'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=1000&auto=format&fit=crop&q=80',
              fit: BoxFit.cover,
            ),
          ),

          // Scrim overlay
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x26000000),
                    Colors.transparent,
                    Colors.transparent,
                    Color(0xD9000000),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.22, 0.55, 1.0],
                ),
              ),
            ),
          ),

          // Top Badges
          Positioned(
            top: 14.0,
            left: 14.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                  decoration: BoxDecoration(color: const Color(0xE62ECC71), borderRadius: BorderRadius.circular(AppRadius.pill)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      Text('Live · Blue Tokai', style: AppTextStyles.caption.copyWith(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.0)),
                    ],
                  ),
                ),
                const SizedBox(height: 8.0),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 4.0),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(AppRadius.pill)),
                  child: Text('↑ 3.4 km away', style: AppTextStyles.caption.copyWith(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600)),
                )
              ],
            ),
          ),

          // Top Right Flag
          Positioned(
            top: 14.0,
            right: 14.0,
            child: Container(
              width: 34.0,
              height: 34.0,
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
              child: const Icon(Icons.flag_outlined, color: Colors.white, size: 18),
            ),
          ),

          // Bottom card text segments
          Positioned(
            left: 14.0,
            right: 14.0,
            bottom: 16.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date schedule chips
                Row(
                  children: [
                    _buildSchedChip(AppColors.brandPrimary, '📅 TODAY', isSolid: true),
                    const SizedBox(width: 7.0),
                    _buildSchedChip(Colors.black.withValues(alpha: 0.45), '🕗 8:30 PM'),
                    const SizedBox(width: 7.0),
                    _buildSchedChip(Colors.black.withValues(alpha: 0.45), '👥 Dinner'),
                  ],
                ),
                const SizedBox(height: 10.0),

                Text('Pasta & Honest Chats', style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 20.0)),
                const SizedBox(height: 3.0),
                Text('Looking to swap travel stories over pasta 🍝', style: AppTextStyles.body.copyWith(color: Colors.white70, fontSize: 12.5)),
                const SizedBox(height: 12.0),

                // Info tags
                Row(
                  children: [
                    _buildInfoChip('💗 88% match'),
                    const SizedBox(width: 7.0),
                    _buildInfoChip('☕ Just 1'),
                    const SizedBox(width: 7.0),
                    _buildInfoChip('🪙 I\'ll pay'),
                  ],
                ),
                const SizedBox(height: 12.0),

                // User profile strip
                Container(
                  padding: const EdgeInsets.all(9.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  child: Row(
                    children: [
                      ClipOval(
                        child: CachedNetworkImage(imageUrl: user.photoThumb, width: 38, height: 38, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('${user.firstName}, ${user.age}', style: AppTextStyles.bodyBold.copyWith(color: Colors.white, fontSize: 13.0)),
                                const SizedBox(width: 4.0),
                                const Icon(Icons.check_circle, color: AppColors.brandPrimary, size: 12.0),
                              ],
                            ),
                            Text('she/her · Foodie', style: AppTextStyles.caption.copyWith(color: Colors.white70, fontSize: 10.5)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.read<NavigationCubit>().navigateTo('profile_detail', arguments: user),
                        child: Text(
                          'Profile →',
                          style: AppTextStyles.bodyBold.copyWith(color: const Color(0xFFFFD7E0), fontSize: 11.5),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSchedChip(Color bgColor, String text, {bool isSolid = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}
