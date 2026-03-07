import 'package:flutter/material.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/domain/models/recipe/recipe_model.dart';
import 'package:nutrition_app/repo/remote/extends/recipe_extend.dart';

class RecipesViewModel with ChangeNotifier {
  final DIManager diManager;

  RecipesViewModel({required this.diManager}) {
    _init();
  }

  // Состояния загрузки
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  // Ошибка
  String? _error;
  String? get error => _error;

  // Рецепты с кэшированием
  List<RecipeWithIngredients> _recipes = [];
  List<RecipeWithIngredients> get recipes => _recipes;

  // Пагинация
  int _currentPage = 0;
  final int _pageSize = 20;
  bool _hasMore = true;
  bool get hasMore => _hasMore;

  // Инициализация
  Future<void> _init() async {
    await loadRecipes();
  }

  // Загрузка рецептов (первая страница)
  Future<void> loadRecipes() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await diManager.remoteRepository.getMyRecipes(
        limit: _pageSize,
        offset: 0,
      );

      _recipes = response.data;
      _currentPage = 1;
      _hasMore = response.data.length >= _pageSize;

      if (_recipes.isEmpty) {
        _error = 'У вас пока нет рецептов';
      }
    } catch (e) {
      _error = 'Ошибка при загрузке рецептов: ${e.toString()}';
      diManager.snackBarService.showError(_error!);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Загрузка следующей страницы
  Future<void> loadMoreRecipes() async {
    if (_isLoadingMore || !_hasMore) return;

    try {
      _isLoadingMore = true;
      notifyListeners();

      final response = await diManager.remoteRepository.getMyRecipes(
        limit: _pageSize,
        offset: _currentPage * _pageSize,
      );

      _recipes.addAll(response.data);
      _currentPage++;
      _hasMore = response.data.length >= _pageSize;

      notifyListeners();
    } catch (e) {
      diManager.snackBarService.showError('Ошибка при загрузке дополнительных рецептов: ${e.toString()}');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Обновление списка (pull-to-refresh)
  Future<void> refreshRecipes() async {
    try {
      _error = null;
      notifyListeners();

      final response = await diManager.remoteRepository.getMyRecipes(
        limit: _pageSize,
        offset: 0,
      );

      _recipes = response.data;
      _currentPage = 1;
      _hasMore = response.data.length >= _pageSize;

      if (_recipes.isEmpty) {
        _error = 'У вас пока нет рецептов';
      }

      notifyListeners();
    } catch (e) {
      _error = 'Ошибка при обновлении рецептов: ${e.toString()}';
      diManager.snackBarService.showError(_error!);
      notifyListeners();
    }
  }

  // Удаление рецепта
  Future<void> deleteRecipe(int recipeId) async {
    try {
      await diManager.remoteRepository.deleteRecipe(recipeId);

      // Оптимистичное обновление UI
      _recipes.removeWhere((recipe) => recipe.recipe.id == recipeId);
      notifyListeners();

      diManager.snackBarService.showSuccess('Рецепт удален');
    } catch (e) {
      diManager.snackBarService.showError('Ошибка при удалении рецепта: ${e.toString()}');
      // В случае ошибки перезагружаем список
      await refreshRecipes();
    }
  }

  // Проверка, нужно ли загружать еще данные
  bool get shouldLoadMore => !_isLoadingMore && _hasMore && _recipes.isNotEmpty;

  // Обработчик конца списка
  void onScrollEnd() {
    if (shouldLoadMore) {
      loadMoreRecipes();
    }
  }

  // Форматирование даты для отображения
  String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Сегодня';
    } else if (difference.inDays == 1) {
      return 'Вчера';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} дня назад';
    } else {
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    }
  }

  // Получение общей питательной ценности рецепта
  Map<String, double> getRecipeNutrition(RecipeWithIngredients recipe) {
    double calories = 0;
    double protein = 0;
    double fat = 0;
    double carbs = 0;

    for (final ingredient in recipe.ingredients) {
      final weight = ingredient.amountGrams;
      final caloriesPer100g = ingredient.caloriesPer100g ?? 0;
      final proteinPer100g = ingredient.proteinPer100g ?? 0;
      final fatPer100g = ingredient.fatPer100g ?? 0;
      final carbsPer100g = ingredient.carbsPer100g ?? 0;

      calories += (caloriesPer100g * weight) / 100;
      protein += (proteinPer100g * weight) / 100;
      fat += (fatPer100g * weight) / 100;
      carbs += (carbsPer100g * weight) / 100;
    }

    return {
      'calories': calories,
      'protein': protein,
      'fat': fat,
      'carbs': carbs,
    };
  }

  // Получение отформатированной питательной ценности
  String getFormattedNutrition(RecipeWithIngredients recipe) {
    final nutrition = getRecipeNutrition(recipe);
    return '${nutrition['calories']!.round()} ккал • Б:${nutrition['protein']!.round()}г • Ж:${nutrition['fat']!.round()}г • У:${nutrition['carbs']!.round()}г';
  }
}