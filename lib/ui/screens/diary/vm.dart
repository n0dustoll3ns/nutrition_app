import 'package:flutter/material.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/domain/models/diary/diary_model.dart';
import 'package:nutrition_app/repo/remote/extends/diary_extend.dart';

class DiaryViewModel with ChangeNotifier {
  final DIManager diManager;

  DiaryViewModel({required this.diManager});

  // Состояние загрузки
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Текущая выбранная дата
  DateTime _selectedDate = DateTime.now();
  DateTime get selectedDate => _selectedDate;

  // Записи дневника
  List<DiaryEntry> _entries = [];
  List<DiaryEntry> get entries => _entries;

  // Сводка по дню
  DiarySummary? _summary;
  DiarySummary? get summary => _summary;

  // Ошибка
  String? _error;
  String? get error => _error;

  // Инициализация
  Future<void> init() async {
    await loadDiaryData();
  }

  // Загрузка данных дневника
  Future<void> loadDiaryData() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final dateStr = _formatDate(_selectedDate);
      
      // Загружаем записи и сводку параллельно
      final results = await Future.wait([
        diManager.remoteRepository.getDiaryEntries(date: dateStr, daysCount: 1),
        diManager.remoteRepository.getDiarySummary(date: dateStr, daysCount: 1),
      ]);

      final entriesResponse = results[0] as DiaryEntriesResponse;
      final summaryResponse = results[1] as DiarySummary;

      _entries = entriesResponse.entries;
      _summary = summaryResponse;
    } catch (e) {
      _error = 'Ошибка при загрузке данных: ${e.toString()}';
      diManager.snackBarService.showError(_error!);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Изменение выбранной даты
  Future<void> selectDate(DateTime date) async {
    _selectedDate = date;
    await loadDiaryData();
  }

  // Переход на предыдущий день
  Future<void> previousDay() async {
    final newDate = _selectedDate.subtract(const Duration(days: 1));
    await selectDate(newDate);
  }

  // Переход на следующий день
  Future<void> nextDay() async {
    final newDate = _selectedDate.add(const Duration(days: 1));
    await selectDate(newDate);
  }

  // Переход на сегодня
  Future<void> goToToday() async {
    await selectDate(DateTime.now());
  }

  // Удаление записи
  Future<void> deleteEntry(String entryId) async {
    try {
      await diManager.remoteRepository.deleteDiaryEntry(entryId);
      
      // Оптимистичное обновление UI
      _entries.removeWhere((entry) => entry.id == entryId);
      notifyListeners();
      
      // Перезагружаем сводку
      await _reloadSummary();
      
      diManager.snackBarService.showSuccess('Запись удалена');
    } catch (e) {
      _error = 'Ошибка при удалении записи: ${e.toString()}';
      diManager.snackBarService.showError(_error!);
      // В случае ошибки перезагружаем все данные
      await loadDiaryData();
    }
  }

  // Группировка записей по типам приемов пищи
  Map<String, List<DiaryEntry>> get entriesByMealType {
    final Map<String, List<DiaryEntry>> grouped = {};
    
    for (final entry in _entries) {
      final mealType = entry.mealType;
      grouped.putIfAbsent(mealType, () => []);
      grouped[mealType]!.add(entry);
    }
    
    // Сортируем типы приемов пищи в логическом порядке
    final orderedMealTypes = ['breakfast', 'lunch', 'dinner', 'snack'];
    final Map<String, List<DiaryEntry>> ordered = {};
    
    for (final mealType in orderedMealTypes) {
      if (grouped.containsKey(mealType)) {
        ordered[mealType] = grouped[mealType]!;
      }
    }
    
    // Добавляем остальные типы, если есть
    for (final mealType in grouped.keys) {
      if (!ordered.containsKey(mealType)) {
        ordered[mealType] = grouped[mealType]!;
      }
    }
    
    return ordered;
  }

  // Получение записей для конкретного типа приема пищи
  List<DiaryEntry> getEntriesForMealType(String mealType) {
    return entriesByMealType[mealType] ?? [];
  }

  // Расчет суммарных калорий для типа приема пищи
  double getCaloriesForMealType(String mealType) {
    final entries = getEntriesForMealType(mealType);
    // TODO: Реализовать расчет калорий на основе нутриентов
    // Пока возвращаем 0, так как в модели DiaryEntry нет поля с калориями
    // Нужно будет получать информацию о продукте через API
    // Используем entries для подавления предупреждения о неиспользуемой переменной
    if (entries.isNotEmpty) {
      // В будущем здесь будет расчет калорий
    }
    return 0.0;
  }

  // Форматирование даты для API
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Перезагрузка сводки
  Future<void> _reloadSummary() async {
    try {
      final dateStr = _formatDate(_selectedDate);
      _summary = await diManager.remoteRepository.getDiarySummary(date: dateStr, daysCount: 1);
      notifyListeners();
    } catch (e) {
      // Игнорируем ошибку при обновлении сводки
    }
  }

  // Проверка, является ли выбранная дата сегодняшним днем
  bool get isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
           _selectedDate.month == now.month &&
           _selectedDate.day == now.day;
  }

  // Получение отформатированной даты для отображения
  String get formattedDate {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));
    
    if (_selectedDate.year == today.year &&
        _selectedDate.month == today.month &&
        _selectedDate.day == today.day) {
      return 'Сегодня';
    } else if (_selectedDate.year == yesterday.year &&
               _selectedDate.month == yesterday.month &&
               _selectedDate.day == yesterday.day) {
      return 'Вчера';
    } else if (_selectedDate.year == tomorrow.year &&
               _selectedDate.month == tomorrow.month &&
               _selectedDate.day == tomorrow.day) {
      return 'Завтра';
    } else {
      return '${_selectedDate.day.toString().padLeft(2, '0')}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.year}';
    }
  }
}