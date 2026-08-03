import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../bloc/home/home_bloc.dart';
import '../../bloc/navigation/navigation_cubit.dart';
import '../../bloc/compliment/compliment_cubit.dart';
import '../../bloc/chat/chat_cubit.dart';
import '../../widgets/top_bar.dart';
import '../../widgets/shimmer_loader.dart';
import '../../widgets/profile_stack.dart';
import '../../widgets/compliment_sheet.dart';
import '../../widgets/filter_sheet.dart';

class HomeScreen extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const HomeScreen({super.key, required this.scaffoldKey});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showToast = false;
  String _toastMessage = '';
  Timer? _boostTimer;

  @override
  void initState() {
    super.initState();
    _boostTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        final homeBloc = context.read<HomeBloc>();
        if (homeBloc.state.isBoostActive) {
          homeBloc.add(UpdateBoostTimer());
        }
      }
    });
  }

  @override
  void dispose() {
    _boostTimer?.cancel();
    super.dispose();
  }

  void _triggerToast(String message) {
    setState(() {
      _toastMessage = message;
      _showToast = true;
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _showToast = false;
        });
      }
    });
  }

  void _openComplimentSheet(BuildContext context, String userName, String section) {
    context.read<ComplimentCubit>().openComplimentSheet(section);
    final bottomSheetFuture = showModalBottomSheet(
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
              context.read<NavigationCubit>().navigateTo(
                'compliment_ideas',
                arguments: context.read<HomeBloc>().state.users[context.read<HomeBloc>().state.currentIndex],
              );
            },
            onSend: (text, isRose) {
              Navigator.pop(context);
              _triggerToast('Rose + 💬 Comment sent! ✨ Opening chat…');
              
              final homeBloc = context.read<HomeBloc>();
              final chatCubit = context.read<ChatCubit>();
              final navCubit = context.read<NavigationCubit>();
              
              // Simulate opening chat after toast dismisses
              Future.delayed(const Duration(milliseconds: 1600), () {
                final activeUser = homeBloc.state.users[homeBloc.state.currentIndex];
                
                // Initialize chat if not exists
                chatCubit.markAsRead(activeUser.id);
                if (isRose) {
                  chatCubit.sendRoseGift(activeUser.id);
                }
                chatCubit.sendMessage(activeUser.id, text);
                
                // Swipe top card away
                homeBloc.add(SwipeCard(isLike: true, userId: activeUser.id));
                
                // Navigate to chat screen
                navCubit.navigateTo(
                  'chat_conversation',
                  arguments: activeUser,
                );
              });
            },
          ),
        );
      },
    );
    
    final compCubit = context.read<ComplimentCubit>();
    bottomSheetFuture.then((_) {
      compCubit.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Custom Top bar actions
            BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                return TopBar(
                  onMenuTap: () => widget.scaffoldKey.currentState?.openDrawer(),
                  onNotificationsTap: () => context.read<NavigationCubit>().navigateTo('notifications'),
                  onFilterTap: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (bContext) {
                        return FilterSheet(
                          initialFilters: state.activeFilters,
                          onApply: (filters) {
                            Navigator.pop(bContext);
                            context.read<HomeBloc>().add(ApplyFilters(filters: filters));
                            _triggerToast('Filters applied! ✨');
                          },
                        );
                      },
                    );
                  },
                  onBoostTap: () {
                    context.read<HomeBloc>().add(ToggleBoost());
                    final wasActive = state.isBoostActive;
                    _triggerToast(!wasActive ? 'Boost activated! ⚡ 30:00 remaining' : 'Boost deactivated');
                  },
                  onDailyTap: () {
                    _triggerToast(state.isBoostActive
                        ? '⚡ Boost Active: ${state.boostRemaining ?? "30:00"}'
                        : 'Daily swipes: 25 remaining');
                  },
                );
              },
            ),

            // Pull-to-Refresh stack area
            Expanded(
              child: Stack(
                children: [
                  RefreshIndicator(
                    color: AppColors.brandPrimary,
                    onRefresh: () async {
                      context.read<HomeBloc>().add(RefreshHomeUsers());
                      await Future.delayed(const Duration(milliseconds: 1000));
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: BlocConsumer<HomeBloc, HomeState>(
                            listener: (context, state) {
                              if (state.status == HomeStatus.loaded && state.swipeHistory.isEmpty) {
                                // Initialize chat list profiles when home feed loaded
                                context.read<ChatCubit>().initializeChats(state.users);
                              }
                            },
                            builder: (context, state) {
                              switch (state.status) {
                                case HomeStatus.initial:
                                case HomeStatus.loading:
                                  return const ShimmerLoader();
                                case HomeStatus.error:
                                  return _buildErrorState(context);
                                case HomeStatus.empty:
                                  return _buildEmptyState(context);
                                case HomeStatus.loaded:
                                  return ProfileStack(
                                    users: state.users,
                                    currentIndex: state.currentIndex,
                                    onSwipe: (isLike) {
                                      final activeUser = state.users[state.currentIndex];
                                      context.read<HomeBloc>().add(SwipeCard(isLike: isLike, userId: activeUser.id));
                                      _triggerToast(isLike ? 'Liked! ❤️' : 'Passed ✕');
                                    },
                                    onUndo: () {
                                      if (state.swipeHistory.isEmpty) {
                                        _triggerToast('No cards to rewind!');
                                      } else {
                                        context.read<HomeBloc>().add(RewindCard());
                                        _triggerToast('Rewound card ↺');
                                      }
                                    },
                                    onDetailTap: (user) {
                                      context.read<NavigationCubit>().navigateTo(
                                        'profile_detail',
                                        arguments: user,
                                      );
                                    },
                                    onRoseTap: () {
                                      final activeUser = state.users[state.currentIndex];
                                      _openComplimentSheet(context, activeUser.firstName, 'Photo');
                                    },
                                  );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Custom visual overlay toast notifier
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    bottom: _showToast ? 16.0 : -80.0,
                    left: 16.0,
                    right: 16.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                      decoration: BoxDecoration(
                        color: AppColors.bgDark.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(14.0),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.white, size: 16.0),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Text(
                              _toastMessage,
                              style: AppTextStyles.bodyBold.copyWith(
                                fontSize: 13.0,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📡', style: TextStyle(fontSize: 44.0)),
            const SizedBox(height: AppSpacing.m),
            Text('Couldn\'t load profiles', style: AppTextStyles.h2),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Check your connection and try again.',
              style: AppTextStyles.caption.copyWith(fontSize: 13.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.l),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 26.0, vertical: 11.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              onPressed: () => context.read<HomeBloc>().add(FetchHomeUsers()),
              child: Text('Retry', style: AppTextStyles.button.copyWith(fontSize: 14.0)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 44.0)),
            const SizedBox(height: AppSpacing.m),
            Text('You\'re all caught up', style: AppTextStyles.h2),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Check back later for new profiles nearby.',
              style: AppTextStyles.caption.copyWith(fontSize: 13.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.l),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 26.0, vertical: 11.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              onPressed: () => context.read<HomeBloc>().add(RefreshHomeUsers()),
              child: Text('Refresh', style: AppTextStyles.button.copyWith(fontSize: 14.0)),
            ),
          ],
        ),
      ),
    );
  }
}
