import 'package:flutter/material.dart';

class DateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final String formattedDate;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final Function(DateTime) onDateSelected;

  const DateSelector({
    super.key,
    required this.selectedDate,
    required this.formattedDate,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Заголовок
          Text(
            'Дневник питания',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),

          // Выбор даты
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Кнопка предыдущего дня
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: onPreviousDay,
                tooltip: 'Предыдущий день',
              ),

              // Текущая дата
              Expanded(
                child: GestureDetector(
                  onTap: () => _showDatePicker(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formattedDate,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Кнопка следующего дня
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: onNextDay,
                tooltip: 'Следующий день',
              ),
            ],
          ),

          // Быстрые действия
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Кнопка "Вчера"
              OutlinedButton(
                onPressed: () {
                  final yesterday = selectedDate.subtract(const Duration(days: 1));
                  onDateSelected(yesterday);
                },
                child: const Text('Вчера'),
              ),
              const SizedBox(width: 8),

              // Кнопка "Сегодня"
              FilledButton(
                onPressed: () {
                  onDateSelected(DateTime.now());
                },
                child: const Text('Сегодня'),
              ),
              const SizedBox(width: 8),

              // Кнопка "Завтра"
              OutlinedButton(
                onPressed: () {
                  final tomorrow = selectedDate.add(const Duration(days: 1));
                  onDateSelected(tomorrow);
                },
                child: const Text('Завтра'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showDatePicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('ru', 'RU'),
    );

    if (picked != null && picked != selectedDate) {
      onDateSelected(picked);
    }
  }
}