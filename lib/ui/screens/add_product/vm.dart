import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/domain/models/diary/diary_model.dart';
import 'package:nutrition_app/ui/screens/add_product/models/portion.dart';
import 'package:nutrition_app/repo/remote/extends/food_extend.dart';
import 'package:nutrition_app/repo/remote/extends/diary_extend.dart';

class AddProductViewModel with ChangeNotifier {
  final DIManager diManager;
  final DateTime selectedDate;

  AddProductViewModel({
    required this.diManager,
    required this.selectedDate,
  });

  // Состояние поиска
  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  
  Timer? _searchDebounceTimer;
  static const Duration _searchDebounceDuration = Duration(milliseconds: 500);

  // Результаты поиска
  List<ProductDisplayItem> _searchResults = [];
  List<ProductDisplayItem> get searchResults => _searchResults;
  
  bool _isSearching = false;
  bool get isSearching => _isSearching;
  
  String? _searchError;
  String? get searchError => _searchError;

  // Выбранный прием пищи
  String _selectedMealType = 'breakfast';
  String get selectedMealType => _selectedMealType;
  
  final List<String> _availableMealTypes = ['breakfast', 'lunch', 'dinner', 'snack'];
  List<String> get availableMealTypes => _availableMealTypes;

  // Состояние добавления продукта
  String? _addingProductId;
  String? get addingProductId => _addingProductId;
  
  bool _isAddingProduct = false;
  bool get isAddingProduct => _isAddingProduct;
  
  String? _addProductError;
  String? get addProductError => _addProductError;

  // Сводка дня
  DiarySummary? _daySummary;
  DiarySummary? get daySummary => _daySummary;
  
  bool _isLoadingSummary = false;
  bool get isLoadingSummary => _isLoadingSummary;

  // Инициализация
  Future<void> init() async {
    await _loadDaySummary();
  }

  // Обновление запроса поиска
  void updateSearchQuery(String query) {
    _searchQuery = query.trim();
    
    // Отменяем предыдущий таймер
    _searchDebounceTimer?.cancel();
    
    if (_searchQuery.isEmpty) {
      _clearSearchResults();
      return;
    }
    
    // Запускаем новый таймер для debounce
    _searchDebounceTimer = Timer(_searchDebounceDuration, () {
      _performSearch();
    });
    
    notifyListeners();
  }

  // Выбор приема пищи
  void selectMealType(String mealType) {
    if (_availableMealTypes.contains(mealType)) {
      _selectedMealType = mealType;
      notifyListeners();
    }
  }

  // Быстрое добавление продукта (стандартная порция)
  Future<void> addProductQuick(ProductDisplayItem product) async {
    if (_isAddingProduct) return;
    
    _isAddingProduct = true;
    _addingProductId = product.foodWithNutrients.food.fdcId.toString();
    notifyListeners();
    
    try {
      final request = CreateDiaryEntryRequest(
        fdcId: product.foodWithNutrients.food.fdcId,
        quantity: product.standardPortion.amount,
        unit: product.standardPortion.unit,
        amountGrams: product.standardPortion.unit == 'g' 
            ? product.standardPortion.amount 
            : _convertToGrams(product.standardPortion.amount, product.standardPortion.unit),
        mealType: _selectedMealType,
        date: _formatDate(selectedDate),
      );
      
      await diManager.remoteRepository.createDiaryEntry(request);
      
      // Обновляем сводку дня
      await _loadDaySummary();
      
      // Показываем успешное сообщение
      diManager.snackBarService.showSuccess('Продукт добавлен');
      
    } catch (e) {
      _addProductError = 'Ошибка при добавлении продукта: ${e.toString()}';
      diManager.snackBarService.showError(_addProductError!);
    } finally {
      _isAddingProduct = false;
      _addingProductId = null;
      notifyListeners();
    }
  }

  // Добавление продукта с кастомным количеством
  Future<void> addProductWithAmount(
    ProductDisplayItem product,
    double amount,
    String unit,
  ) async {
    if (_isAddingProduct) return;
    
    _isAddingProduct = true;
    _addingProductId = product.foodWithNutrients.food.fdcId.toString();
    notifyListeners();
    
    try {
      final request = CreateDiaryEntryRequest(
        fdcId: product.foodWithNutrients.food.fdcId,
        quantity: amount,
        unit: unit,
        amountGrams: unit == 'g' ? amount : _convertToGrams(amount, unit),
        mealType: _selectedMealType,
        date: _formatDate(selectedDate),
      );
      
      await diManager.remoteRepository.createDiaryEntry(request);
      
      // Обновляем сводку дня
      await _loadDaySummary();
      
      // Показываем успешное сообщение
      diManager.snackBarService.showSuccess('Продукт добавлен');
      
    } catch (e) {
      _addProductError = 'Ошибка при добавлении продукта: ${e.toString()}';
      diManager.snackBarService.showError(_addProductError!);
    } finally {
      _isAddingProduct = false;
      _addingProductId = null;
      notifyListeners();
    }
  }

  // Получение русского названия приема пищи
  String getMealTypeDisplayName(String mealType) {
    switch (mealType) {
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

  // Очистка результатов поиска
  void clearSearch() {
    _searchQuery = '';
    _clearSearchResults();
    notifyListeners();
  }

  // Приватные методы

  Future<void> _performSearch() async {
    if (_searchQuery.isEmpty) {
      _clearSearchResults();
      return;
    }
    
    _isSearching = true;
    _searchError = null;
    notifyListeners();
    
    try {
      final response = await diManager.remoteRepository.searchFoods(
        query: _searchQuery,
        limit: 20,
      );
      
      _searchResults = response.data
          .map((food) => ProductDisplayItem.fromFoodWithNutrients(food))
          .toList();
      
    } catch (e) {
      _searchError = 'Ошибка при поиске продуктов: ${e.toString()}';
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void _clearSearchResults() {
    _searchResults.clear();
    _searchError = null;
    _isSearching = false;
  }

  Future<void> _loadDaySummary() async {
    _isLoadingSummary = true;
    notifyListeners();
    
    try {
      final dateStr = _formatDate(selectedDate);
      _daySummary = await diManager.remoteRepository.getDiarySummary(
        date: dateStr,
        daysCount: 1,
      );
    } catch (e) {
      // Игнорируем ошибку загрузки сводки
      _daySummary = null;
    } finally {
      _isLoadingSummary = false;
      notifyListeners();
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  double _convertToGrams(double amount, String unit) {
    // Простая конвертация для демонстрации
    // В реальном приложении нужна более сложная логика
    switch (unit.toLowerCase()) {
      case 'kg':
        return amount * 1000;
      case 'ml':
        return amount; // Для воды 1 мл = 1 г
      case 'l':
        return amount * 1000;
      default:
        return amount;
    }
  }

  // Очистка ресурсов
  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    super.dispose();
  }
}