import 'dart:convert';

import 'package:nutrition_app/domain/models/recipe/recipe_model.dart';
import 'package:nutrition_app/repo/remote/rest_repository.dart';

extension RecipeExt on RestRepository {
  // 1. Создание рецепта
  Future<RecipeWithIngredients> createRecipe(RecipeCreate request) async {
    final res = await postRequest(
      url: '/api/v1/recipes',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken, headerContentJson]),
      body: request.toJson(),
    );
    if (res == null) throw Exception('Не удалось создать рецепт');
    try {
      return RecipeWithIngredients.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при создании рецепта: ${e.toString()}');
    }
  }

  // 2. Получение рецепта по ID
  Future<RecipeWithIngredients> getRecipeById(int id) async {
    final res = await getRequest(
      url: '/api/v1/recipes/$id',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось получить рецепт');
    try {
      return RecipeWithIngredients.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при получении рецепта: ${e.toString()}');
    }
  }

  // 3. Обновление рецепта
  Future<RecipeWithIngredients> updateRecipe({
    required int id,
    required RecipeUpdate request,
  }) async {
    final res = await putRequest(
      url: '/api/v1/recipes/$id',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken, headerContentJson]),
      body: request.toJson(),
    );
    if (res == null) throw Exception('Не удалось обновить рецепт');
    try {
      return RecipeWithIngredients.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при обновлении рецепта: ${e.toString()}');
    }
  }

  // 4. Удаление рецепта
  Future<void> deleteRecipe(int id) async {
    final res = await deleteRequest(
      url: '/api/v1/recipes/$id',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось удалить рецепт');
  }

  // 5. Получение моих рецептов
  Future<RecipeSearchResponse> getMyRecipes({
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await getRequest(
      url: '/api/v1/recipes/my?limit=$limit&offset=$offset',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось получить мои рецепты');
    try {
      return RecipeSearchResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при получении моих рецептов: ${e.toString()}');
    }
  }

  // 6. Получение публичных рецептов
  Future<RecipeSearchResponse> getPublicRecipes({
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await getRequest(
      url: '/api/v1/recipes/public?limit=$limit&offset=$offset',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось получить публичные рецепты');
    try {
      return RecipeSearchResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при получении публичных рецептов: ${e.toString()}');
    }
  }

  // 7. Поиск рецептов
  Future<RecipeSearchResponse> searchRecipes({
    required String query,
    int limit = 20,
    int offset = 0,
    bool publicOnly = true,
  }) async {
    final res = await getRequest(
      url: '/api/v1/recipes/search?q=$query&limit=$limit&offset=$offset&publicOnly=$publicOnly',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось выполнить поиск рецептов');
    try {
      return RecipeSearchResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при поиске рецептов: ${e.toString()}');
    }
  }

  // 8. Добавление рецепта в мою книгу
  Future<void> addRecipeToMyBook(int id) async {
    final res = await postRequest(
      url: '/api/v1/recipes/$id/add-to-my-book',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось добавить рецепт в книгу');
  }

  // 9. Получение моей книги рецептов
  Future<RecipeSearchResponse> getMyRecipeBook({
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await getRequest(
      url: '/api/v1/recipes/my-book?limit=$limit&offset=$offset',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось получить мою книгу рецептов');
    try {
      return RecipeSearchResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при получении книги рецептов: ${e.toString()}');
    }
  }

  // 10. Объединенный поиск (продукты + рецепты)
  Future<CombinedSearchResponse> combinedSearch({
    required String query,
    int limit = 20,
    int offset = 0,
    bool includeFoods = true,
    bool includeRecipes = true,
    bool recipesPublicOnly = true,
  }) async {
    final url = '/api/v1/search/combined?'
        'q=$query'
        '&limit=$limit'
        '&offset=$offset'
        '&includeFoods=$includeFoods'
        '&includeRecipes=$includeRecipes'
        '&recipesPublicOnly=$recipesPublicOnly';
    
    final res = await getRequest(
      url: url,
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось выполнить объединенный поиск');
    try {
      return CombinedSearchResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при объединенном поиске: ${e.toString()}');
    }
  }
}