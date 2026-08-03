import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../bloc/navigation/navigation_cubit.dart';
import '../../bloc/home/home_bloc.dart';
import '../../widgets/notification_tile.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _activeFilter = 'All';

  final List<String> _filters = ['All', 'Likes & roses', 'Matches', 'Gifts', 'Date plans'];

  @override
  Widget build(BuildContext context) {
    final homeState = context.read<HomeBloc>().state;
    final hasUsers = homeState.status == HomeStatus.loaded && homeState.users.isNotEmpty;

    // Use users in list for notifications mock
    final user1 = hasUsers ? homeState.users[0] : null;
    final user2 = hasUsers ? homeState.users[1] : null;
    final user3 = hasUsers ? homeState.users[2] : null;

    final List<Map<String, dynamic>> allNotifs = [
      {
        'imageUrl': user1?.photoThumb,
        'title': user1 != null ? user1.firstName : 'Aanya',
        'message': 'sent you a Rose',
        'quoteText': 'A little something to brighten your day 🌹',
        'timeAgo': '2m ago',
        'actionText': 'Open chat',
        'badgeEmoji': '🌹',
        'isUnread': true,
        'isSystemIcon': false,
        'filter': 'Likes & roses',
      },
      {
        'imageUrl': user2?.photoThumb,
        'title': 'It\'s a match with',
        'message': user2 != null ? '${user2.firstName}, ${user2.age}' : 'Dev, 26',
        'quoteText': null,
        'timeAgo': '1h ago',
        'actionText': 'Send a message',
        'badgeEmoji': '💖',
        'isUnread': true,
        'isSystemIcon': false,
        'filter': 'Matches',
      },
      {
        'imageUrl': null,
        'title': 'Date Approved',
        'message': 'Your dinner date at Blue Tokai is scheduled for 8:30 PM today.',
        'quoteText': null,
        'timeAgo': '3h ago',
        'actionText': 'View details',
        'badgeEmoji': null,
        'isUnread': false,
        'isSystemIcon': true,
        'filter': 'Date plans',
      },
      {
        'imageUrl': user3?.photoThumb,
        'title': user3 != null ? user3.firstName : 'Rohan',
        'message': 'sent you a gift',
        'quoteText': 'A cup of digital coffee to keep you coding! ☕',
        'timeAgo': 'Yesterday',
        'actionText': 'Say thanks',
        'badgeEmoji': '🎁',
        'isUnread': false,
        'isSystemIcon': false,
        'filter': 'Gifts',
      },
    ];

    // Filter notifications
    final filteredNotifs = _activeFilter == 'All' 
        ? allNotifs 
        : allNotifs.where((n) => n['filter'] == _activeFilter).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.read<NavigationCubit>().goBack(),
                        child: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 24),
                      ),
                      const SizedBox(width: 12.0),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notifications', style: AppTextStyles.h1.copyWith(fontSize: 21.0)),
                          const SizedBox(height: 2.0),
                          Text('9 new updates', style: AppTextStyles.caption.copyWith(fontSize: 11.5, color: Colors.grey)),
                        ],
                      )
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All marked as read'), backgroundColor: AppColors.brandPrimary),
                      );
                    },
                    child: Text(
                      'Mark all read',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.brandPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Filter pills
            Container(
              height: 50.0,
              padding: const EdgeInsets.only(bottom: 12.0),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isActive = _activeFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _activeFilter = filter;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.textPrimary : AppColors.bgCard,
                          border: Border.all(color: AppColors.divider),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              filter,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: isActive ? (AppColors.isDarkMode ? Colors.black : Colors.white) : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Today section label
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              child: Text(
                'TODAY',
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF999999),
                  letterSpacing: 0.6,
                ),
              ),
            ),

            // Notification List
            Expanded(
              child: filteredNotifs.isEmpty
                  ? const Center(child: Text('No updates in this category.'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: filteredNotifs.length,
                      itemBuilder: (context, index) {
                        final n = filteredNotifs[index];
                        return NotificationTile(
                          imageUrl: n['imageUrl'],
                          title: n['title'],
                          message: n['message'],
                          quoteText: n['quoteText'],
                          timeAgo: n['timeAgo'],
                          actionText: n['actionText'],
                          badgeEmoji: n['badgeEmoji'],
                          isUnread: n['isUnread'],
                          isSystemIcon: n['isSystemIcon'],
                          onActionPressed: () {
                            if (n['actionText'] == 'Open chat' || n['actionText'] == 'Send a message') {
                              if (user1 != null) {
                                context.read<NavigationCubit>().navigateTo('chat_conversation', arguments: user1);
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Action: ${n['actionText']}')),
                              );
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
