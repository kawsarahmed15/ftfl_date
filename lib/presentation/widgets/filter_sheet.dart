import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/app_gradients.dart';

class FilterSheet extends StatefulWidget {
  final Map<String, dynamic> initialFilters;
  final Function(Map<String, dynamic>) onApply;

  const FilterSheet({
    super.key,
    required this.initialFilters,
    required this.onApply,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late String _gender;
  late double _maxDistance;
  late RangeValues _ageRange;

  @override
  void initState() {
    super.initState();
    _gender = widget.initialFilters['gender'] as String? ?? 'All';
    _maxDistance = (widget.initialFilters['maxDistance'] as num? ?? 15.0).toDouble();
    
    final minAge = (widget.initialFilters['minAge'] as num? ?? 18.0).toDouble();
    final maxAge = (widget.initialFilters['maxAge'] as num? ?? 50.0).toDouble();
    _ageRange = RangeValues(minAge, maxAge);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.bottomSheet),
          topRight: Radius.circular(AppRadius.bottomSheet),
        ),
      ),
      padding: EdgeInsets.only(
        top: 10.0,
        left: 18.0,
        right: 18.0,
        bottom: MediaQuery.of(context).padding.bottom + 18.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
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

          Text('Filters', style: AppTextStyles.h1.copyWith(fontSize: 20.0)),
          const SizedBox(height: 16.0),

          // Gender select
          Text('SHOW ME', style: AppTextStyles.eyebrow),
          const SizedBox(height: 8.0),
          Row(
            children: [
              _buildGenderOption('All'),
              const SizedBox(width: 8.0),
              _buildGenderOption('Male'),
              const SizedBox(width: 8.0),
              _buildGenderOption('Female'),
            ],
          ),
          const SizedBox(height: 20.0),

          // Distance select
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('MAX DISTANCE', style: AppTextStyles.eyebrow),
              Text(
                '${_maxDistance.toInt()} km',
                style: AppTextStyles.bodyBold.copyWith(fontSize: 13.0, color: AppColors.brandPrimary),
              ),
            ],
          ),
          Slider(
            value: _maxDistance,
            min: 1.0,
            max: 30.0,
            activeColor: AppColors.brandPrimary,
            inactiveColor: Colors.grey.shade300,
            onChanged: (val) {
              setState(() {
                _maxDistance = val;
              });
            },
          ),
          const SizedBox(height: 16.0),

          // Age select
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('AGE RANGE', style: AppTextStyles.eyebrow),
              Text(
                '${_ageRange.start.toInt()} - ${_ageRange.end.toInt()}',
                style: AppTextStyles.bodyBold.copyWith(fontSize: 13.0, color: AppColors.brandPrimary),
              ),
            ],
          ),
          RangeSlider(
            values: _ageRange,
            min: 18.0,
            max: 60.0,
            activeColor: AppColors.brandPrimary,
            inactiveColor: Colors.grey.shade300,
            onChanged: (val) {
              setState(() {
                _ageRange = val;
              });
            },
          ),
          const SizedBox(height: 24.0),

          // Submit
          GestureDetector(
            onTap: () {
              widget.onApply({
                'gender': _gender,
                'maxDistance': _maxDistance,
                'minAge': _ageRange.start,
                'maxAge': _ageRange.end,
              });
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14.0),
              decoration: BoxDecoration(
                gradient: AppGradients.brandGradient,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Center(
                child: Text('Apply Filters', style: AppTextStyles.button.copyWith(fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderOption(String val) {
    final isActive = _gender == val;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _gender = val;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            color: isActive ? AppColors.brandPrimary.withValues(alpha: 0.15) : AppColors.bgCard,
            border: Border.all(color: isActive ? AppColors.brandPrimary : AppColors.divider, width: 1.5),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          alignment: Alignment.center,
          child: Text(
            val,
            style: AppTextStyles.bodyBold.copyWith(
              fontSize: 13.0,
              color: isActive ? AppColors.brandPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
