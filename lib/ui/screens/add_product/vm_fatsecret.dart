import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nutrition_app/auth/fatsecret_auth_service.dart';
import 'package:nutrition_app/configuration/model/fatsecret_config.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/domain/models/diary/diary_model.dart';
import 'package:nutrition_app/repo/cache/food_cache.dart';
import 'package:nutrition_app/repo/remote/fatsecret/fatsecret_repository.dart';
import 'package:nutrition_app/repo/remote/fatsecret/mock_fatsecret_repository.dart';
import 'package:nutrition_app/ui/screens/add_product/adapters/fatsecret_adapter.dart';
import 'package:nutrition_app/ui/screens/add_product/models/portion.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddProductFatSecretViewModel with ChangeNotifier {
  final DIManager diManager;
  final DateTime selectedDate;
  final bool useMockRepository;

  // FatSecret компоненты
  late final IFatSecretConfig _config;
  late final SharedPreferences _prefs;
  late final FoodCache _foodCache;
  late final FatSecretAuthService _authService;
  late final FatSecretRepository _fatSecretRepository;
  late final MockFatSecretRepository _mockRepository;

  AddProductFatSecretViewModel({
    required this.diManager,
    required this.selectedDate,
    this.useMockRepository = false,
  }) {
    _init();
  }

  Future<void> _init() async {
    // Инициализируем FatSecret компоненты
    _config = DevFatSecretConfig();
    _prefs = await SharedPreferences.getInstance();
    _foodCache = FoodCache(_prefs);
    _authService = FatSecretAuthService(config: _config, prefs: _prefs);
    
    if (useMockRepository) {
      _mockRepository = MockFatSecretRepository();
    } else {
      _fatSecretRepository = FatSecretRepository(
        config: _config,
        authService: _authService,
        foodCache: _foodCache,
      );
    }

    await _loadDaySummary();
  }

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

  // Состояние аутентификации
  bool get isAuthenticated => useMockRepository || _authService.isAuthenticated;

  bool _isAuthenticating = false;
  bool get isAuthenticating => _isAuthenticating;

  String? _authError;
  String? get authError => _authError;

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

  // Аутентификация с FatSecret
  Future<bool> authenticate() async {
    if (useMockRepository) {
      return true; // Mock репозиторий не требует аутентификации
    }

    if (_authService.isAuthenticated) {
      return true;
    }

    _isAuthenticating = true;
    _authError = null;
    notifyListeners();

    try {
      // TODO: Реализовать UI для аутентификации через WebView
      // Пока просто возвращаем false, так как нужен UI компонент
      _authError = 'Аутентификация через FatSecret требует реализации UI';
      return false;
    } catch (e) {
      _authError = 'Ошибка аутентификации: ${e.toString()}';
      return false;
    } finally {
      _isAuthenticating = false;
      notifyListeners();
    }
  }

  // Быстрое добавление продукта (стандартная порция)
  Future<void> addProductQuick(ProductDisplayItem product) async {
    if (_isAddingProduct) return;

    // Проверяем аутентификацию
    if (!isAuthenticated) {
      final authenticated = await authenticate();
      if (!authenticated) {
        diManager.snackBarService.showError('Требуется аутентификация с FatSecret');
        return;
      }
    }

    _isAddingProduct = true;
    _addingProductId = product.foodWithNutrients.food.fdcId.toString();
    notifyListeners();

    try {
      if (useMockRepository) {
        await _mockRepository.addFoodEntry(
          foodId: product.foodWithNutrients.food.fdcId.toString(),
          foodName: product.name,
          servingAmount: product.standardPortion.amount,
          servingUnit: product.standardPortion.unit,
          date: selectedDate,
          mealType: _selectedMealType,
        );
      } else {
        await _fatSecretRepository.addFoodEntry(
          foodId: product.foodWithNutrients.food.fdcId.toString(),
          foodName: product.name,
          servingAmount: product.standardPortion.amount,
          servingUnit: product.standardPortion.unit,
          date: selectedDate,
          mealType: _selectedMealType,
        );
      }

      // Обновляем сводку дня
      await _loadDaySummary();

      // Показываем успешное сообщение
      diManager.snackBarService.showSuccess('Продукт добавлен в дневник FatSecret');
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
  Future<void> addProductWithAmount(ProductDisplayItem product, double amount, String unit) async {
    if (_isAddingProduct) return;

    // Проверяем аутентификацию
    if (!isAuthenticated) {
      final authenticated = await authenticate();
      if (!authenticated) {
        diManager.snackBarService.showError('Требуется аутентификация с FatSecret');
        return;
      }
    }

    _isAddingProduct = true;
    _addingProductId = product.foodWithNutrients.food.fdcId.toString();
    notifyListeners();

    try {
      if (useMockRepository) {
        await _mockRepository.addFoodEntry(
          foodId: product.foodWithNutrients.food.fdcId.toString(),
          foodName: product.name,
          servingAmount: amount,
          servingUnit: unit,
          date: selectedDate,
          mealType: _selectedMealType,
        );
      } else {
        await _fatSecretRepository.addFoodEntry(
          foodId: product.foodWithNutrients.food.fdcId.toString(),
          foodName: product.name,
          servingAmount: amount,
          servingUnit: unit,
          date: selectedDate,
          mealType: _selectedMealType,
        );
      }

      // Обновляем сводку дня
      await _loadDaySummary();

      // Показываем успешное сообщение
      diManager.snackBarService.showSuccess('Продукт добавлен в дневник FatSecret');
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

  // Очистка кэша
  Future<void> clearCache() async {
    await _foodCache.clearAll();
    diManager.snackBarService.showSuccess('Кэш очищен');
  }

  // Получение статистики кэша
  Map<String, dynamic> getCacheStats() {
    return _foodCache.getStats();
  }

  // Приватные методы

  Future<void> _performSearch() async {
    if (_searchQuery.isEmpty) {
      _clearSearchResults();
      return;
    }

    // Проверяем аутентификацию
    if (!isAuthenticated) {
      final authenticated = await authenticate();
      if (!authenticated) {
        _searchError = 'Требуется аутентификация с FatSecret';
        _searchResults = [];
        notifyListeners();
        return;
      }
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      if (useMockRepository) {
        final response = await _mockRepository.searchFoods(
          query: _searchQuery,
          maxResults: 20,
          pageNumber: 0,
        );

        _searchResults = response.foods
            .map((food) => FatSecretAdapter.toProductDisplayItem(food))
            .toList();
      } else {
        final response = await _fatSecretRepository.searchFoods(
          query: _searchQuery,
          maxResults: 20,
          pageNumber: 0,
        );

        _searchResults = response.foods
            .map((food) => FatSecretAdapter.toProductDisplayItem(food))
            .toList();
      }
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
    // В текущей реализации FatSecret не предоставляет сводку дня через API
    // Можно либо оставить эту функциональность для локального дневника,
    // либо отключить ее при использовании FatSecret
    
    _isLoadingSummary = true;
    notifyListeners();

    try {
      // TODO: Реализовать получение сводки из FatSecret API если возможно
      // Пока оставляем пустую реализацию
      _daySummary = null;
    } catch (e) {
      // Игнорируем ошибку загрузки сводки
      _daySummary = null;
    }

    _isLoadingSummary = false;
    notifyListeners();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Очистка ресурсов
  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    super.dispose();
  }
}