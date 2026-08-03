import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/text_styles.dart';

class EventCard extends StatelessWidget {
  final String bannerUrl;
  final String month;
  final String day;
  final String title;
  final String time;
  final String location;
  final List<String> attendeePhotos;
  final String attendeesLabel;
  final VoidCallback onJoinTap;
  final VoidCallback onTap;
  final bool isJoined;

  const EventCard({
    super.key,
    required this.bannerUrl,
    required this.month,
    required this.day,
    required this.title,
    required this.time,
    required this.location,
    required this.attendeePhotos,
    required this.attendeesLabel,
    required this.onJoinTap,
    required this.onTap,
    required this.isJoined,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 10.0,
              offset: Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image & Date Badge Overlay
          Stack(
            children: [
              CachedNetworkImage(
                imageUrl: bannerUrl,
                height: 140.0,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 10.0,
                left: 10.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 5.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        month.toUpperCase(),
                        style: AppTextStyles.eyebrow.copyWith(
                          fontSize: 8.5,
                          color: AppColors.brandPrimary,
                        ),
                      ),
                      Text(
                        day,
                        style: AppTextStyles.h1.copyWith(
                          fontSize: 15.0,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Event Info Body
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyBold.copyWith(fontSize: 15.0),
                ),
                const SizedBox(height: 8.0),
                
                // Time row
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14.0, color: Color(0xFF777777)),
                    const SizedBox(width: 6.0),
                    Text(
                      time,
                      style: AppTextStyles.caption.copyWith(fontSize: 12.0, color: const Color(0xFF777777)),
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),
                
                // Location row
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14.0, color: Color(0xFF777777)),
                    const SizedBox(width: 6.0),
                    Expanded(
                      child: Text(
                        location,
                        style: AppTextStyles.caption.copyWith(fontSize: 12.0, color: const Color(0xFF777777)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                // Footer Row (Attendee stack & Join button)
                const SizedBox(height: 10.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // Avatar stack
                        Row(
                          children: List.generate(
                            attendeePhotos.length,
                            (index) => Transform.translate(
                              offset: Offset(index * -8.0, 0),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2.0),
                                ),
                                child: ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: attendeePhotos[index],
                                    width: 24.0,
                                    height: 24.0,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Offset label adjusting for avatar overlap spacing
                        Transform.translate(
                          offset: Offset((attendeePhotos.length - 1) * -4.0, 0),
                          child: Text(
                            attendeesLabel,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 11.0,
                              color: const Color(0xFF999999),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Join Button
                    GestureDetector(
                      onTap: onJoinTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 7.0),
                        decoration: BoxDecoration(
                          color: isJoined ? AppColors.brandPrimary : Colors.transparent,
                          border: Border.all(color: AppColors.brandPrimary, width: 1.5),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          isJoined ? 'Joined ✓' : 'Join',
                          style: AppTextStyles.button.copyWith(
                            fontSize: 12.0,
                            color: isJoined ? Colors.white : AppColors.brandPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    ));
  }
}
