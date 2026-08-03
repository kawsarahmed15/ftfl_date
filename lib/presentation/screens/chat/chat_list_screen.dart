import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../bloc/chat/chat_cubit.dart';
import '../../bloc/navigation/navigation_cubit.dart';
import '../../widgets/conversation_tile.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String _activeFilter = 'All';

  final List<String> _filters = ['All', 'Unread', 'Online', 'Nearby', 'Date plans'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Messages', style: AppTextStyles.h1),
                  Container(
                    width: 40.0,
                    height: 40.0,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Icon(Icons.settings, color: AppColors.textPrimary, size: 20),
                  ),
                ],
              ),
            ),

            // Search Bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 11.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 1))],
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Color(0xFF999999), size: 16),
                  const SizedBox(width: 8.0),
                  Text(
                    'Search matches or messages',
                    style: AppTextStyles.body.copyWith(color: const Color(0xFF999999), fontSize: 13.5),
                  ),
                ],
              ),
            ),

            Expanded(
              child: BlocBuilder<ChatCubit, ChatState>(
                builder: (context, state) {
                  if (state.activeChats.isEmpty) {
                    return const Center(child: Text('No messages yet.'));
                  }

                  // Apply filter
                  var filteredUsers = state.activeChats;
                  if (_activeFilter == 'Online') {
                    filteredUsers = filteredUsers.where((u) => u.isOnline).toList();
                  } else if (_activeFilter == 'Unread') {
                    filteredUsers = filteredUsers.where((u) => (state.unreadCounts[u.id] ?? 0) > 0).toList();
                  }

                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // New Matches Row
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('NEW MATCHES', style: AppTextStyles.eyebrow.copyWith(color: const Color(0xFF999999))),
                                  Text('See all →', style: AppTextStyles.caption.copyWith(color: AppColors.brandPrimary, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 10.0),
                              SizedBox(
                                height: 80.0,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: state.activeChats.length,
                                  itemBuilder: (context, index) {
                                    final match = state.activeChats[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 14.0),
                                      child: Column(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: AppColors.brandPrimary, width: 2.5),
                                            ),
                                            padding: const EdgeInsets.all(2.0),
                                            child: ClipOval(
                                              child: CachedNetworkImage(
                                                imageUrl: match.photoThumb,
                                                width: 44.0,
                                                height: 44.0,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4.0),
                                          Text(match.firstName, style: AppTextStyles.caption.copyWith(fontSize: 11.0, color: AppColors.textPrimary)),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Filters row
                        SizedBox(
                          height: 50.0,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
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
                                      color: isActive ? const Color(0xFF1A1A1A) : Colors.white,
                                      border: Border.all(color: AppColors.divider),
                                      borderRadius: BorderRadius.circular(AppRadius.pill),
                                    ),
                                    child: Center(
                                      child: Text(
                                        filter,
                                        style: TextStyle(
                                          fontFamily: AppTextStyles.fontFamily,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: isActive ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Conversations list
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredUsers.length,
                            itemBuilder: (context, index) {
                              final user = filteredUsers[index];
                              final history = state.chatHistory[user.id] ?? [];
                              final lastMsg = history.isNotEmpty ? history.last.text : 'No messages yet';
                              final isTyping = state.typingStatus[user.id] ?? false;
                              final unreadCount = state.unreadCounts[user.id] ?? 0;

                              return ConversationTile(
                                user: user,
                                lastMessage: lastMsg,
                                timeString: '2h ago',
                                unreadCount: unreadCount,
                                isTyping: isTyping,
                                onTap: () {
                                  context.read<ChatCubit>().markAsRead(user.id);
                                  context.read<NavigationCubit>().navigateTo('chat_conversation', arguments: user);
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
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
