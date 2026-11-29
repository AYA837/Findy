import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class CategorySelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelected;

  const CategorySelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const categories = <String>[
    'Phones',
    'Keys',
    'Tech',
    'Wallets and cards',
    'Bags',
    'Documents',
    'Clothing',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((category) {
        final isSelected = selected == category;
        return ChoiceChip(
          label: Text(category),
          selected: isSelected,
          onSelected: (_) => onSelected(category),
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.card,
          side: BorderSide(
            color: isSelected ? AppColors.accent : AppColors.border,
          ),
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : AppColors.secondaryText,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
      }).toList(),
    );
  }
}
