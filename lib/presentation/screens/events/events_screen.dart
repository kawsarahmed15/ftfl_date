import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../widgets/event_card.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  int _selectedDayOffset = 0;
  final Set<String> _joinedEventTitles = {};

  final List<Map<String, dynamic>> _mockEvents = [
    {
      'bannerUrl': 'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=1000&auto=format&fit=crop&q=80',
      'month': 'AUG',
      'day': '24',
      'title': 'Sunset Rooftop Mixer',
      'time': 'Monday, 6:00 PM - 9:00 PM',
      'location': 'The High Room, Pune',
      'attendees': [
        'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150&auto=format&fit=crop&q=80',
      ],
      'attendeesLabel': '+24 going',
      'description': 'Mingle with like-minded singles in Pune, enjoy drinks and food under the twilight, and enjoy music. First drink is on us!',
      'organizer': 'FTFL Date Club',
      'mapUrl': 'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=600&auto=format&fit=crop&q=80',
    },
    {
      'bannerUrl': 'https://images.unsplash.com/photo-1550966871-3ed3cdb5ed0c?w=1000&auto=format&fit=crop&q=80',
      'month': 'AUG',
      'day': '26',
      'title': 'Intimate Dining & Live Jazz',
      'time': 'Wednesday, 8:00 PM - 11:00 PM',
      'location': 'Shisha Cafe, Koregaon Park',
      'attendees': [
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&auto=format&fit=crop&q=80',
        'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=150&auto=format&fit=crop&q=80',
      ],
      'attendeesLabel': '+12 going',
      'description': 'Unwind with the soothing rhythms of live jazz and fine dining. An intimate setup designed to spark authentic conversations and meaningful connections.',
      'organizer': 'Pune Jazz Association & FTFL',
      'mapUrl': 'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=600&auto=format&fit=crop&q=80',
    },
  ];

  void _showEventDetails(Map<String, dynamic> ev) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isJoined = _joinedEventTitles.contains(ev['title']);
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.bottomSheet)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // Banner Image with overlay close button
                  Stack(
                    children: [
                      CachedNetworkImage(
                        imageUrl: ev['bannerUrl'],
                        height: 220.0,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: 16.0,
                        right: 16.0,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(6.0),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, color: Colors.white, size: 20.0),
                          ),
                        ),
                      ),
                      // Date Badge overlay
                      Positioned(
                        bottom: 16.0,
                        left: 16.0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.0),
                            boxShadow: const [
                              BoxShadow(color: Colors.black12, blurRadius: 8.0)
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                ev['month'].toUpperCase(),
                                style: AppTextStyles.eyebrow.copyWith(
                                  color: AppColors.brandPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 6.0),
                              Text(
                                ev['day'],
                                style: AppTextStyles.h1.copyWith(
                                  fontSize: 16.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Details Content (Scrollable)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            ev['title'],
                            style: AppTextStyles.h1.copyWith(fontSize: 22.0),
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            'Organized by ${ev['organizer']}',
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 13.0,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          // Time & Location Info Row block
                          _buildDetailIconRow(Icons.access_time_filled, 'When', ev['time']),
                          const SizedBox(height: 12.0),
                          _buildDetailIconRow(Icons.location_on_rounded, 'Where', ev['location']),
                          const SizedBox(height: 24.0),

                          // Description
                          Text(
                            'ABOUT THE EVENT',
                            style: AppTextStyles.eyebrow.copyWith(
                              color: AppColors.brandPrimary,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            ev['description'],
                            style: AppTextStyles.body.copyWith(
                              fontSize: 14.0,
                              height: 1.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 24.0),

                          // Attendees Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'WHO\'S GOING',
                                style: AppTextStyles.eyebrow.copyWith(
                                  color: AppColors.brandPrimary,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                ev['attendeesLabel'],
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10.0),
                          Row(
                            children: [
                              ...List.generate(
                                (ev['attendees'] as List).length,
                                (idx) => Padding(
                                  padding: const EdgeInsets.only(right: 10.0),
                                  child: Container(
                                    width: 44.0,
                                    height: 44.0,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.divider, width: 2.0),
                                    ),
                                    child: ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl: ev['attendees'][idx],
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // A generic extra avatar representing others
                              Container(
                                width: 44.0,
                                height: 44.0,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.divider, width: 2.0),
                                ),
                                child: const Center(
                                  child: Text('+15', style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: Colors.grey)),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 28.0),

                          // Venue Map Preview
                          Text(
                            'LOCATION MAP',
                            style: AppTextStyles.eyebrow.copyWith(
                              color: AppColors.brandPrimary,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 10.0),
                          Container(
                            height: 140.0,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(16.0),
                              border: Border.all(color: AppColors.divider),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CachedNetworkImage(
                                  imageUrl: ev['mapUrl'],
                                  fit: BoxFit.cover,
                                ),
                                Container(color: Colors.black12),
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20.0),
                                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10.0)],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.directions, color: AppColors.brandPrimary, size: 16.0),
                                        const SizedBox(width: 6.0),
                                        Text('Get Directions', style: AppTextStyles.button.copyWith(fontSize: 12.0, color: AppColors.brandPrimary)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Join Button Block
                  Container(
                    padding: EdgeInsets.only(
                      left: 20.0,
                      right: 20.0,
                      bottom: MediaQuery.of(context).padding.bottom + 16.0,
                      top: 16.0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: AppColors.divider)),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52.0,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isJoined ? Colors.grey.shade200 : AppColors.brandPrimary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26.0),
                          ),
                        ),
                        onPressed: () {
                          // Toggle Join State
                          setState(() {
                            if (isJoined) {
                              _joinedEventTitles.remove(ev['title']);
                            } else {
                              _joinedEventTitles.add(ev['title']);
                            }
                          });
                          // Update bottom sheet state
                          setSheetState(() {});
                          
                          // Show toast / snackbar feedback
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isJoined ? 'Left "${ev['title']}"' : 'Joined "${ev['title']}"! Check My Plans.'),
                              backgroundColor: AppColors.brandPrimary,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Text(
                          isJoined ? 'LEAVE EVENT' : 'JOIN THIS EVENT',
                          style: AppTextStyles.button.copyWith(
                            fontSize: 14.0,
                            fontWeight: FontWeight.bold,
                            color: isJoined ? AppColors.textPrimary : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailIconRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: AppColors.brandPrimary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.brandPrimary, size: 18.0),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                  fontSize: 11.0,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                value,
                style: AppTextStyles.bodyBold.copyWith(
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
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
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Events', style: AppTextStyles.h1),
                  Container(
                    width: 40.0,
                    height: 40.0,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Icon(Icons.calendar_month, color: AppColors.textPrimary, size: 20),
                  ),
                ],
              ),
            ),

            // Horizontal date strip
            _buildDateStrip(),
            const SizedBox(height: 14.0),

            // Events List
            Expanded(
              child: ListView.builder(
                itemCount: _mockEvents.length,
                itemBuilder: (context, index) {
                  final ev = _mockEvents[index];
                  final isJoined = _joinedEventTitles.contains(ev['title']);
                  return EventCard(
                    bannerUrl: ev['bannerUrl'],
                    month: ev['month'],
                    day: ev['day'],
                    title: ev['title'],
                    time: ev['time'],
                    location: ev['location'],
                    attendeePhotos: List<String>.from(ev['attendees']),
                    attendeesLabel: ev['attendeesLabel'],
                    isJoined: isJoined,
                    onTap: () => _showEventDetails(ev),
                    onJoinTap: () {
                      setState(() {
                        if (isJoined) {
                          _joinedEventTitles.remove(ev['title']);
                        } else {
                          _joinedEventTitles.add(ev['title']);
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isJoined ? 'Left "${ev['title']}"' : 'Joined "${ev['title']}"! Check My Plans.'),
                          backgroundColor: AppColors.brandPrimary,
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

  Widget _buildDateStrip() {
    final today = DateTime.now();
    final List<String> weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return SizedBox(
      height: 70.0,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: 7,
        itemBuilder: (context, index) {
          final targetDate = today.add(Duration(days: index));
          final dow = weekdays[targetDate.weekday - 1];
          final dnum = targetDate.day.toString();
          final isActive = _selectedDayOffset == index;

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDayOffset = index;
                });
              },
              child: Container(
                width: 52.0,
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.brandPrimary : Colors.white,
                  border: Border.all(color: AppColors.divider, width: 1.5),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  children: [
                    Text(
                      dow,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w600,
                        color: isActive ? Colors.white70 : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      dnum,
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 15.0,
                        color: isActive ? Colors.white : AppColors.textPrimary,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
