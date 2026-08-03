import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../../domain/entity/user_entity.dart';
import '../../bloc/home/home_bloc.dart';
import '../../bloc/chat/chat_cubit.dart';
import '../../bloc/navigation/navigation_cubit.dart';

class AdmirersScreen extends StatelessWidget {
  const AdmirersScreen({super.key});

  void _showUnlockDialog(BuildContext context, UserEntity admirer) {
    showDialog(
      context: context,
      builder: (dContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFBF6F0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: Text('Unlock Admirer', style: AppTextStyles.h2.copyWith(fontSize: 18.0)),
          content: Text(
            'Would you like to match with this admirer and start chatting?',
            style: AppTextStyles.body.copyWith(fontSize: 13.5, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dContext),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
              ),
              onPressed: () {
                Navigator.pop(dContext);
                
                // Add them to active chats and send first message
                context.read<ChatCubit>().markAsRead(admirer.id);
                context.read<ChatCubit>().sendMessage(
                  admirer.id,
                  "Hey! Thanks for liking my profile, let's start chatting! 😊",
                );
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Matched with ${admirer.firstName}! 💖 Opening chat…'),
                    backgroundColor: AppColors.brandPrimary,
                    duration: const Duration(milliseconds: 1500),
                  ),
                );

                // Navigate directly to conversation
                context.read<NavigationCubit>().navigateTo('chat_conversation', arguments: admirer);
              },
              child: Text(
                'Match! 💖',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Admirers', style: AppTextStyles.h1),
                  const SizedBox(height: 2.0),
                  Text('People who liked you', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 12.5)),
                ],
              ),
            ),

            // Filter pills
            Container(
              height: 48.0,
              padding: const EdgeInsets.only(bottom: 12.0),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                children: [
                  _buildFilterPill('All', true),
                  const SizedBox(width: 8.0),
                  _buildFilterPill('New', false),
                  const SizedBox(width: 8.0),
                  _buildFilterPill('Roses sent', false),
                ],
              ),
            ),

            // Grid of locked/blurred admirer cards
            Expanded(
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) {
                  final listUsers = state.users.isNotEmpty ? state.users : const [];
                  if (listUsers.isEmpty) {
                    return const Center(child: Text('No admirers yet.'));
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.74,
                      crossAxisSpacing: 12.0,
                      mainAxisSpacing: 12.0,
                    ),
                    itemCount: listUsers.length,
                    itemBuilder: (context, index) {
                      final admirer = listUsers[index];
                      // Alternate blur effect to simulate locked states
                      final bool isLocked = admirer.index % 2 != 0;

                      return GestureDetector(
                        onTap: () {
                          if (isLocked) {
                            _showUnlockDialog(context, admirer);
                          } else {
                            context.read<NavigationCubit>().navigateTo('profile_detail', arguments: admirer);
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.bgCard,
                            borderRadius: BorderRadius.circular(20.0),
                            boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 10.0, offset: Offset(0, 2))],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            children: [
                              // Blurred/Locked profile image
                              Positioned.fill(
                                child: isLocked
                                    ? ClipRect(
                                        child: ImageFiltered(
                                          imageFilter: ImageFilter.blur(sigmaX: 9.0, sigmaY: 9.0),
                                          child: CachedNetworkImage(
                                            imageUrl: admirer.photoMedium,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      )
                                    : CachedNetworkImage(
                                        imageUrl: admirer.photoMedium,
                                        fit: BoxFit.cover,
                                      ),
                              ),

                              // Image darkening scrim
                              Positioned.fill(
                                child: Container(
                                  color: Colors.black.withValues(alpha: isLocked ? 0.35 : 0.15),
                                ),
                              ),

                              // Lock overlay text
                              if (isLocked)
                                const Positioned.fill(
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.lock_outline, color: Colors.white, size: 28.0),
                                        SizedBox(height: 6.0),
                                        Text(
                                          'Upgrade to see',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                            backgroundColor: Colors.black38,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              // Details bottom overlay
                              Positioned(
                                left: 12.0,
                                right: 12.0,
                                bottom: 10.0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            isLocked ? 'Hidden' : '${admirer.firstName}, ${admirer.age}',
                                            style: AppTextStyles.bodyBold.copyWith(color: Colors.white, fontSize: 13.0),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2.0),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFDEAF0),
                                              borderRadius: BorderRadius.circular(AppRadius.pill),
                                            ),
                                            child: Text(
                                              '${admirer.matchPercentage}% Match',
                                              style: AppTextStyles.caption.copyWith(
                                                fontSize: 9.0,
                                                color: AppColors.brandPrimary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    
                                    // Quick action button
                                    if (!isLocked)
                                      Container(
                                        width: 34.0,
                                        height: 34.0,
                                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                        child: const Icon(Icons.favorite, color: AppColors.brandPrimary, size: 16.0),
                                      )
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: isActive ? AppColors.brandPrimary : Colors.white,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Center(
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
