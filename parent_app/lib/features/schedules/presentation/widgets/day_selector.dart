import 'package:flutter/material.dart';

import '../../../../core/utils/date_utils.dart';

class DaySelector extends StatelessWidget {
  final List<int> selectedDays;
  final ValueChanged<List<int>> onChanged;

  const DaySelector({super.key, required this.selectedDays, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: List.generate(7, (index) {
        final day = index + 1;
        final isSelected = selectedDays.contains(day);
        return ChoiceChip(
          label: Text(AppDateUtils.dayOfWeek(day)),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) {
              onChanged([...selectedDays, day]);
            } else {
              onChanged(selectedDays.where((d) => d != day).toList());
            }
          },
        );
      }),
    );
  }
}
