import 'package:flutter/material.dart';
import 'package:nutrition_app/domain/models/diary/diary_model.dart';
import 'diary_entry_item.dart';

class MealSection extends StatelessWidget {
  final String mealType;
  final List<DiaryEntry> entries;
  final double totalCalories;
  final VoidCallback onAddEntry;
  final Function(String) onDeleteEntry;

  const MealSection({
    super.key,
    required this.mealType,
    required this.entries,
    required this.totalCalories,
    required this.onAddEntry,
    required this.onDeleteEntry,
  });

  @override
  Widget build(BuildContext context) {
    final mealTypeLabel = _getMealTypeLabel(mealType);
    final mealTypeIcon = _getMealTypeIcon(mealType);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок раздела
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(mealTypeIcon, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        mealTypeLabel,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  if (totalCalories > 0)
                    Chip(
                      label: Text(
                        '${totalCalories.toStringAsFixed(0)} ккал',
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                    ),
                ],
              ),
            ),

            // Список записей
            if (entries.isNotEmpty)
              Column(
                children: [
                  ...entries.map((entry) => DiaryEntryItem(
                        entry: entry,
                        onDelete: () => onDeleteEntry(entry.id),
                      )),
                  const SizedBox(height: 8),
                ],
              ),

            // Кнопка добавления
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: OutlinedButton.icon(
                onPressed: onAddEntry,
                icon: const Icon(Icons.add, size: 18),
                label: Text('Добавить в $mealTypeLabel'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMealTypeLabel(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return 'Завтрак';
      case 'lunch':
        return 'Обед';
      case 'dinner':
        return 'Ужин';
      case 'snack':
        return 'Перекус';
      default:
        return mealType;
    }
  }

  IconData _getMealTypeIcon(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Icons.breakfast_dining;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      case 'snack':
        return Icons.local_cafe;
      default:
        return Icons.restaurant;
    }
  }
}