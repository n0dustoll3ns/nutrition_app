import 'package:flutter/material.dart';

class MealTypeSelector extends StatelessWidget {
  final String selectedMealType;
  final List<String> availableMealTypes;
  final Function(String) onMealTypeSelected;
  final String Function(String) getDisplayName;

  const MealTypeSelector({
    super.key,
    required this.selectedMealType,
    required this.availableMealTypes,
    required this.onMealTypeSelected,
    required this.getDisplayName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Прием пищи',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: availableMealTypes
                  .map((mealType) => _buildMealTypeChip(
                        context,
                        mealType,
                        getDisplayName(mealType),
                        isSelected: mealType == selectedMealType,
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealTypeChip(
    BuildContext context,
    String mealType,
    String displayName, {
    required bool isSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(displayName),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            onMealTypeSelected(mealType);
          }
        },
        selectedColor: Theme.of(context).colorScheme.primary,
        labelStyle: TextStyle(
          color: isSelected
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
        ),
        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
      ),
    );
  }
}