import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../domain/entity/user_entity.dart';
import '../../bloc/navigation/navigation_cubit.dart';
import '../../bloc/compliment/compliment_cubit.dart';

class ComplimentIdeasScreen extends StatefulWidget {
  final UserEntity user;

  const ComplimentIdeasScreen({super.key, required this.user});

  @override
  State<ComplimentIdeasScreen> createState() => _ComplimentIdeasScreenState();
}

class _ComplimentIdeasScreenState extends State<ComplimentIdeasScreen> {
  String _activeTab = 'Sweet';
  String? _selectedCompliment;

  final List<String> _tabs = ['Sweet', 'Playful', 'Admiring', 'Flirty', 'Fire'];

  final Map<String, List<String>> _ideas = {
    'Sweet': [
      "Your smile in the cloud forest photos is so genuinely warm.",
      "I love how thoughtful your big dream is. Sustainable fashion is the future!",
      "Roadside chai after a trek sounds like the absolute perfect weekend morning.",
    ],
    'Playful': [
      "Let's debate dessert. I'm taking chocolate fudge, what's your argument?",
      "If we get roadside chai, I get to choose the snacks. Deal?",
      "A sustainable fashion label? Does that mean you can style my messy wardrobe?",
    ],
    'Admiring': [
      "Building products and planning treks? You have amazing drive!",
      "I really admire your ambition to travel the fashion capitals before 30.",
      "You sound like someone who knows exactly what they want out of life.",
    ],
    'Flirty': [
      "If you're as fun in person as your profile, I'm already in trouble.",
      "Debating for an hour and then getting dessert? Sounds like a perfect first date.",
      "Your photos have such a gorgeous aesthetic. Tell me your secrets?",
    ],
    'Fire': [
      "Wow, your style is absolutely on point! 🔥",
      "That cloud forest picture is breathtaking! 🔥",
      "Sustainable fashion and high ambition? You are a catch! 🔥",
    ],
  };

  @override
  Widget build(BuildContext context) {
    final currentIdeas = _ideas[_activeTab] ?? [];

    return Scaffold(
      body: Column(
        children: [
          // Banner area
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + AppSpacing.s,
              bottom: 20.0,
              left: 16.0,
              right: 16.0,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF3E2EC), Color(0xFFE6E9F7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                // Back button row
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () => context.read<NavigationCubit>().goBack(),
                    child: Container(
                      width: 40.0,
                      height: 40.0,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20.0),
                    ),
                  ),
                ),
                const SizedBox(height: 10.0),

                // Icon
                Container(
                  width: 52.0,
                  height: 52.0,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(Icons.forum_outlined, color: AppColors.textPrimary, size: 24.0),
                  ),
                ),
                const SizedBox(height: 12.0),

                // Text titles
                Text('Compliment Ideas', style: AppTextStyles.h1.copyWith(fontSize: 21.0)),
                const SizedBox(height: 4.0),
                Text(
                  'pick one to make a great first impression',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 12.5),
                ),
              ],
            ),
          ),

          // Horizontal scrollable filter pill row
          Container(
            height: 60.0,
            color: AppColors.bgPage,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              itemCount: _tabs.length,
              itemBuilder: (context, index) {
                final tab = _tabs[index];
                final isActive = _activeTab == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _activeTab = tab;
                        _selectedCompliment = null; // Reset selection
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.brandPrimary : const Color(0xFFF7E9EE),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Center(
                        child: Text(
                          tab,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 13.0,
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

          // Vertical suggestion list
          Expanded(
            child: Container(
              color: AppColors.bgPage,
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: currentIdeas.length,
                itemBuilder: (context, index) {
                  final idea = currentIdeas[index];
                  final isSelected = _selectedCompliment == idea;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCompliment = idea;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(15.0),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFEF6F8) : Colors.white,
                          border: Border.all(
                            color: isSelected ? AppColors.brandPrimary : AppColors.divider,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.complimentIdea),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                idea,
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 14.0,
                                  height: 1.45,
                                ),
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 8.0),
                              Container(
                                width: 22.0,
                                height: 22.0,
                                decoration: const BoxDecoration(
                                  color: AppColors.brandPrimary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(Icons.check, size: 12.0, color: Colors.white),
                                ),
                              ),
                            ]
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Sticky bottom Use button
          Container(
            padding: EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: 12.0,
              bottom: MediaQuery.of(context).padding.bottom + 12.0,
            ),
            color: AppColors.bgPage,
            child: GestureDetector(
              onTap: _selectedCompliment != null
                  ? () {
                      context.read<ComplimentCubit>().selectIdea(_selectedCompliment!);
                      
                      // Show bottom sheet again
                      context.read<NavigationCubit>().navigateTo('profile_detail', arguments: widget.user);
                      
                      // Open sheet
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (context.mounted) {
                          context.read<ComplimentCubit>().openComplimentSheet('Photo');
                        }
                      });
                    }
                  : null,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                decoration: BoxDecoration(
                  gradient: _selectedCompliment != null ? AppGradients.brandGradient : null,
                  color: _selectedCompliment != null ? null : const Color(0xFFF3C3D0),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Center(
                  child: Text(
                    'Use this compliment',
                    style: AppTextStyles.button.copyWith(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
