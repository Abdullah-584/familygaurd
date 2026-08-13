import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class RestrictionToggle extends StatelessWidget {
  final bool isRestricted;
  final ValueChanged<bool> onChanged;

  const RestrictionToggle(
      {super.key, required this.isRestricted, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: isRestricted,
      onChanged: onChanged,
      activeThumbColor: AppColors.error,
      activeTrackColor: AppColors.error.withValues(alpha: 0.3),
    );
  }
}
