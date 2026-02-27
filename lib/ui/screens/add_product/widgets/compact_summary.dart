import 'package:flutter/material.dart';
import 'package:nutrition_app/domain/models/diary/diary_model.dart';

class CompactDaySummary extends StatelessWidget {
  final DiarySummary? summary;
  final bool isLoading;

  const CompactDaySummary({super.key, required this.summary, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Съедено сегодня',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (summary == null)
            _buildEmptySummary(context)
          else
            _buildSummaryContent(context, summary!),
        ],
      ),
    );
  }

  Widget _buildEmptySummary(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildNutrientItem(context, 'Калории', '0', 'ккал'),
        _buildNutrientItem(context, 'Белки', '0', 'г'),
        _buildNutrientItem(context, 'Жиры', '0', 'г'),
        _buildNutrientItem(context, 'Углеводы', '0', 'г'),
      ],
    );
  }

  Widget _buildSummaryContent(BuildContext context, DiarySummary summary) {
    return Column(
      children: [
        // Линейный индикатор прогресса (только визуальный, без цели)
        Container(
          height: 4,
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(2)),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: _calculateProgressFactor(summary.totalCalories),
            child: Container(
              decoration: BoxDecoration(color: _getProgressColor(context, summary.totalCalories), borderRadius: BorderRadius.circular(2)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNutrientItem(context, 'Калории', summary.totalCalories.toStringAsFixed(0), 'ккал', isCalories: true),
            _buildNutrientItem(context, 'Белки', summary.totalProtein.toStringAsFixed(1), 'г'),
            _buildNutrientItem(context, 'Жиры', summary.totalFat.toStringAsFixed(1), 'г'),
            _buildNutrientItem(context, 'Углеводы', summary.totalCarbs.toStringAsFixed(1), 'г'),
          ],
        ),
      ],
    );
  }

  Widget _buildNutrientItem(BuildContext context, String label, String value, String unit, {bool isCalories = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 10)),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isCalories ? _getCaloriesColor(context, double.tryParse(value) ?? 0) : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 2),
            Text(unit, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }

  double _calculateProgressFactor(double calories) {
    // Условный прогресс: считаем, что 2000 ккал = 100%
    const double referenceCalories = 2000.0;
    final factor = calories / referenceCalories;
    return factor.clamp(0.0, 1.0);
  }

  Color _getProgressColor(BuildContext context, double calories) {
    const double referenceCalories = 2000.0;
    final ratio = calories / referenceCalories;

    if (ratio < 0.5) {
      return Theme.of(context).colorScheme.primary;
    } else if (ratio < 0.8) {
      return Colors.orange;
    } else {
      return Theme.of(context).colorScheme.error;
    }
  }

  Color _getCaloriesColor(BuildContext context, double calories) {
    const double referenceCalories = 2000.0;
    final ratio = calories / referenceCalories;

    if (ratio < 0.5) {
      return Theme.of(context).colorScheme.primary;
    } else if (ratio < 0.8) {
      return Colors.orange;
    } else {
      return Theme.of(context).colorScheme.error;
    }
  }
}
