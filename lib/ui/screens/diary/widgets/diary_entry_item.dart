import 'package:flutter/material.dart';
import 'package:nutrition_app/domain/models/diary/diary_model.dart';

class DiaryEntryItem extends StatelessWidget {
  final DiaryEntry entry;
  final VoidCallback onDelete;

  const DiaryEntryItem({
    super.key,
    required this.entry,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Dismissible(
        key: Key(entry.id),
        direction: DismissDirection.endToStart,
        background: Container(
          color: Theme.of(context).colorScheme.error,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (direction) async {
          return await _showDeleteConfirmation(context);
        },
        onDismissed: (direction) => onDelete(),
        child: Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Первая строка: название продукта и действия
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _getFoodName(entry),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 20),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 18),
                              SizedBox(width: 8),
                              Text('Редактировать'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 18, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Удалить', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'edit') {
                          _onEdit(context);
                        } else if (value == 'delete') {
                          _onDelete(context);
                        }
                      },
                    ),
                  ],
                ),

                // Вторая строка: количество и калории
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${entry.quantity} ${entry.unit}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    // TODO: Добавить отображение калорий, когда будет информация о продукте
                    Text(
                      '~ ${_calculateCalories()} ккал',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),

                // Третья строка: нутриенты (если есть информация)
                if (_hasNutrientInfo())
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildNutrientChip('Б', '${_getProtein()}г', Colors.blue),
                        _buildNutrientChip('Ж', '${_getFat()}г', Colors.orange),
                        _buildNutrientChip('У', '${_getCarbs()}г', Colors.green),
                      ],
                    ),
                  ),

                // Заметки (если есть)
                if (entry.notes != null && entry.notes!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      entry.notes!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                            fontStyle: FontStyle.italic,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getFoodName(DiaryEntry entry) {
    if (entry.customFoodName != null && entry.customFoodName!.isNotEmpty) {
      return entry.customFoodName!;
    } else if (entry.fdcId != null) {
      // TODO: Получить название продукта из кэша или API
      return 'Продукт #${entry.fdcId}';
    } else {
      return 'Неизвестный продукт';
    }
  }

  String _calculateCalories() {
    // TODO: Реализовать расчет калорий на основе нутриентов продукта
    // Пока возвращаем приблизительное значение
    return (entry.amountGrams * 1.5).toStringAsFixed(0);
  }

  bool _hasNutrientInfo() {
    // TODO: Проверить, есть ли информация о нутриентах
    return false;
  }

  String _getProtein() {
    // TODO: Получить количество белка
    return '0';
  }

  String _getFat() {
    // TODO: Получить количество жиров
    return '0';
  }

  String _getCarbs() {
    // TODO: Получить количество углеводов
    return '0';
  }

  Widget _buildNutrientChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить запись?'),
        content: const Text('Вы уверены, что хотите удалить эту запись? Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  void _onEdit(BuildContext context) {
    // TODO: Переход на экран редактирования записи
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Редактирование записи будет реализовано позже')),
    );
  }

  void _onDelete(BuildContext context) async {
    final confirmed = await _showDeleteConfirmation(context);
    if (confirmed) {
      onDelete();
    }
  }
}