import 'package:flutter/material.dart';
import 'package:nutrition_app/domain/models/diary/diary_model.dart';

class NutritionSummary extends StatelessWidget {
  final DiarySummary? summary;
  final bool isLoading;

  const NutritionSummary({
    super.key,
    required this.summary,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && summary == null) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (summary == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Сводка за день',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Chip(
                    label: Text(
                      '${summary!.totalCalories.toStringAsFixed(0)} ккал',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Макронутриенты
              _buildMacroNutrients(context),
              const SizedBox(height: 16),

              // Прогресс-бары (если есть цели)
              _buildProgressBars(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMacroNutrients(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildNutrientItem(
          context,
          label: 'Белки',
          value: summary!.totalProtein,
          unit: 'г',
          color: Colors.blue,
        ),
        _buildNutrientItem(
          context,
          label: 'Жиры',
          value: summary!.totalFat,
          unit: 'г',
          color: Colors.orange,
        ),
        _buildNutrientItem(
          context,
          label: 'Углеводы',
          value: summary!.totalCarbs,
          unit: 'г',
          color: Colors.green,
        ),
      ],
    );
  }

  Widget _buildNutrientItem(
    BuildContext context, {
    required String label,
    required double value,
    required String unit,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3), width: 2),
          ),
          child: Center(
            child: Text(
              value.toStringAsFixed(0),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        Text(
          '$unit',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                fontSize: 10,
              ),
        ),
      ],
    );
  }

  Widget _buildProgressBars(BuildContext context) {
    // TODO: Добавить логику для отображения прогресса относительно целей
    // Пока просто показываем информационные бары
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Распределение калорий',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 8),
        _buildProgressBar(
          context,
          label: 'Белки',
          value: summary!.totalProtein * 4, // 4 ккал на грамм белка
          total: summary!.totalCalories,
          color: Colors.blue,
        ),
        const SizedBox(height: 4),
        _buildProgressBar(
          context,
          label: 'Жиры',
          value: summary!.totalFat * 9, // 9 ккал на грамм жира
          total: summary!.totalCalories,
          color: Colors.orange,
        ),
        const SizedBox(height: 4),
        _buildProgressBar(
          context,
          label: 'Углеводы',
          value: summary!.totalCarbs * 4, // 4 ккал на грамм углеводов
          total: summary!.totalCalories,
          color: Colors.green,
        ),
      ],
    );
  }

  Widget _buildProgressBar(
    BuildContext context, {
    required String label,
    required double value,
    required double total,
    required Color color,
  }) {
    final percentage = total > 0 ? (value / total * 100) : 0;

    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            color: color,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            '${percentage.toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}