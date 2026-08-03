import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/app_gradients.dart';
import '../bloc/compliment/compliment_cubit.dart';

class ComplimentSheet extends StatefulWidget {
  final String sectionName;
  final VoidCallback onTryIdeasTap;
  final Function(String text, bool isRose) onSend;

  const ComplimentSheet({
    super.key,
    required this.sectionName,
    required this.onTryIdeasTap,
    required this.onSend,
  });

  @override
  State<ComplimentSheet> createState() => _ComplimentSheetState();
}

class _ComplimentSheetState extends State<ComplimentSheet> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    // Pre-fill text if it changes in state
    final initialText = context.read<ComplimentCubit>().state.text;
    _textController.text = initialText;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ComplimentCubit, ComplimentState>(
      listener: (context, state) {
        if (state.text != _textController.text) {
          _textController.text = state.text;
          // Set cursor to end of text
          _textController.selection = TextSelection.fromPosition(
            TextPosition(offset: _textController.text.length),
          );
        }
        if (state.isSent) {
          widget.onSend(state.text, state.isRoseSelected);
          context.read<ComplimentCubit>().reset();
        }
      },
      builder: (context, state) {
        final hasText = state.text.trim().isNotEmpty;

        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFBF6F0),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(AppRadius.bottomSheet),
              topRight: Radius.circular(AppRadius.bottomSheet),
            ),
          ),
          padding: EdgeInsets.only(
            top: 10.0,
            left: 18.0,
            right: 18.0,
            bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 18.0,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pull handle
                Center(
                  child: Container(
                    width: 36.0,
                    height: 4.0,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDDDDD),
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                ),
                const SizedBox(height: 14.0),

                // Title
                Text(
                  'COMPLIMENTING',
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11.0,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  widget.sectionName,
                  style: AppTextStyles.h2.copyWith(fontSize: 20.0),
                ),
                const SizedBox(height: 12.0),

                // Meta stats
                const Row(
                  children: [
                    Text('💬 3 comments', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF555555))),
                    SizedBox(width: 14.0),
                    Text('🌹 2 roses', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF555555))),
                    SizedBox(width: 14.0),
                    Text('🪙 5,258 balance', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF555555))),
                  ],
                ),
                const SizedBox(height: 14.0),

                // Input box with "Try" button inside
                Stack(
                  children: [
                    TextField(
                      controller: _textController,
                      maxLines: 2,
                      maxLength: 140,
                      style: AppTextStyles.body,
                      onChanged: (val) => context.read<ComplimentCubit>().updateText(val),
                      decoration: InputDecoration(
                        hintText: 'Write a sweet compliment…',
                        hintStyle: AppTextStyles.body.copyWith(color: Colors.grey.shade400),
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.only(top: 14.0, bottom: 14.0, left: 14.0, right: 70.0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide(color: AppColors.divider),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide(color: AppColors.brandPrimary, width: 1.5),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 10.0,
                      top: 10.0,
                      child: GestureDetector(
                        onTap: widget.onTryIdeasTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDEEF1),
                            border: Border.all(color: const Color(0xFFF6CFD9)),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lightbulb_outline, size: 14.0, color: AppColors.brandPrimary),
                              const SizedBox(width: 4.0),
                              Text(
                                'Try',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.brandPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                // Character Counter
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4.0, right: 2.0, bottom: 14.0),
                    child: Text(
                      '${state.text.length}/140',
                      style: AppTextStyles.caption.copyWith(color: Colors.grey.shade400, fontSize: 11.0),
                    ),
                  ),
                ),

                // Rose and Select Gift Toggles
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.read<ComplimentCubit>().toggleRose(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11.0),
                          decoration: BoxDecoration(
                            color: state.isRoseSelected ? const Color(0xFFFDEEF1) : Colors.white,
                            border: Border.all(
                              color: state.isRoseSelected ? AppColors.brandPrimary : AppColors.divider,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (state.isRoseSelected) ...[
                                Container(
                                  width: 15.0,
                                  height: 15.0,
                                  decoration: const BoxDecoration(
                                    color: AppColors.brandPrimary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check, size: 9.0, color: Colors.white),
                                ),
                                const SizedBox(width: 6.0),
                              ],
                              Text('🌹 Rose', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.divider, width: 1.5),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Center(
                            child: Text('🎁 Select Gift', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14.0),

                // Send actions row
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: 52.0,
                        height: 52.0,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppColors.brandPrimary, width: 1.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.favorite_border, color: AppColors.brandPrimary, size: 16.0),
                            Text('Like', style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w700, color: AppColors.brandPrimary)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: GestureDetector(
                        onTap: hasText ? () => context.read<ComplimentCubit>().sendCompliment() : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          decoration: BoxDecoration(
                            gradient: hasText ? AppGradients.brandGradient : null,
                            color: hasText ? null : const Color(0xFFF3C3D0),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Center(
                            child: Text(
                              hasText && state.isRoseSelected ? 'Send 🌹 + 💬' : 'Send Compliment',
                              style: AppTextStyles.button.copyWith(fontSize: 14.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
