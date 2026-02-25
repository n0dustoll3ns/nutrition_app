import 'dart:convert';

import 'package:nutrition_app/domain/models/food/food_model.dart';
import 'package:nutrition_app/repo/remote/rest_repository.dart';

extension FoodExt on RestRepository {
  // Поиск продуктов
  Future<FoodSearchResponse> searchFoods({required String query, int limit = 20, int offset = 0}) async {
    final res = await getRequest(
      url: '/api/v1/foods/search?q=$query&limit=$limit&offset=$offset',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось выполнить поиск продуктов');
    try {
      return FoodSearchResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при поиске продуктов: ${e.toString()}');
    }
  }

  // Получение продукта по ID
  Future<FoodWithNutrients> getFoodById(int fdcId) async {
    final res = await getRequest(url: '/api/v1/foods/$fdcId', headers: Map.fromEntries([headerAcceptAll, headerAuthToken]));
    if (res == null) throw Exception('Не удалось получить информацию о продукте');

    try {
      return FoodWithNutrients.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при получении продукта: ${e.toString()}');
    }
  }
}
