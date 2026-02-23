import 'dart:convert';

import 'package:nutrition_app/domain/models/food/food_model.dart';
import 'package:nutrition_app/domain/models/diary/diary_model.dart';
import 'package:nutrition_app/repo/remote/rest_repository.dart';

extension FoodExt on RestRepository {
  // Поиск продуктов
  Future<FoodSearchResponse> searchFoods({
    required String query,
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await getRequest(
      url:
          '/api/v1/protected/foods/search?q=$query&limit=$limit&offset=$offset',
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
    final res = await getRequest(
      url: '/api/v1/protected/foods/$fdcId',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null)
      throw Exception('Не удалось получить информацию о продукте');
    try {
      return FoodWithNutrients.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при получении продукта: ${e.toString()}');
    }
  }

  // Получение записей дневника
  Future<DiaryEntriesResponse> getDiaryEntries({
    required String date,
    int daysCount = 1,
  }) async {
    final res = await getRequest(
      url: '/api/v1/protected/diary/entries?date=$date&daysCount=$daysCount',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось получить записи дневника');
    try {
      return DiaryEntriesResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при получении записей дневника: ${e.toString()}');
    }
  }

  // Создание записи в дневнике
  Future<DiaryEntry> createDiaryEntry(CreateDiaryEntryRequest request) async {
    final res = await postRequest(
      url: '/api/v1/protected/diary/entries',
      headers: Map.fromEntries([
        headerAcceptAll,
        headerAuthToken,
        headerContentJson,
      ]),
      body: request.toJson(),
    );
    if (res == null) throw Exception('Не удалось создать запись в дневнике');
    try {
      return DiaryEntry.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при создании записи: ${e.toString()}');
    }
  }

  // Обновление записи в дневнике
  Future<DiaryEntry> updateDiaryEntry({
    required String entryId,
    required UpdateDiaryEntryRequest request,
  }) async {
    final res = await putRequest(
      url: '/api/v1/protected/diary/entries/$entryId',
      headers: Map.fromEntries([
        headerAcceptAll,
        headerAuthToken,
        headerContentJson,
      ]),
      body: request.toJson(),
    );
    if (res == null) throw Exception('Не удалось обновить запись в дневнике');
    try {
      return DiaryEntry.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при обновлении записи: ${e.toString()}');
    }
  }

  // Удаление записи из дневника
  Future<void> deleteDiaryEntry(String entryId) async {
    final res = await deleteRequest(
      url: '/api/v1/protected/diary/entries/$entryId',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null) throw Exception('Не удалось удалить запись из дневника');
  }

  // Получение суммарной информации по дневнику
  Future<DiarySummary> getDiarySummary({
    required String date,
    int daysCount = 1,
  }) async {
    final res = await getRequest(
      url: '/api/v1/protected/diary/summary?date=$date&daysCount=$daysCount',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null)
      throw Exception('Не удалось получить суммарную информацию');
    try {
      return DiarySummary.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception(
        'Ошибка при получении суммарной информации: ${e.toString()}',
      );
    }
  }

  // Копирование записей между днями
  Future<void> copyDiaryEntries(CopyDiaryRequest request) async {
    final res = await postRequest(
      url: '/api/v1/protected/diary/copy',
      headers: Map.fromEntries([
        headerAcceptAll,
        headerAuthToken,
        headerContentJson,
      ]),
      body: request.toJson(),
    );
    if (res == null) throw Exception('Не удалось скопировать записи');
  }
}
