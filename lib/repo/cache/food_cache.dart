import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nutrition_app/domain/models/fatsecret/fatsecret_food.dart';

/// Кэш для хранения данных о продуктах
class FoodCache {
  final SharedPreferences _prefs;
  
  static const String _searchPrefix = 'fatsecret_search_';
  static const String _foodPrefix = 'fatsecret_food_';
  static const String _timestampSuffix = '_timestamp';
  
  // Время жизни кэша в секундах
  static const int _searchCacheTtl = 24 * 60 * 60; // 24 часа
  static const int _foodCacheTtl = 7 * 24 * 60 * 60; // 7 дней

  FoodCache(this._prefs);

  /// Получает результаты поиска из кэша
  Future<FatSecretFoodSearchResponse?> getSearchResults(String cacheKey) async {
    final fullKey = '$_searchPrefix$cacheKey';
    final timestampKey = '${fullKey}_timestamp';
    
    final cachedData = _prefs.getString(fullKey);
    final cachedTimestamp = _prefs.getInt(timestampKey);
    
    if (cachedData == null || cachedTimestamp == null) {
      return null;
    }
    
    // Проверяем, не истек ли кэш
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (now - cachedTimestamp > _searchCacheTtl) {
      // Удаляем устаревшие данные
      await _prefs.remove(fullKey);
      await _prefs.remove(timestampKey);
      return null;
    }
    
    try {
      final jsonData = jsonDecode(cachedData);
      return FatSecretFoodSearchResponse.fromJson(jsonData);
    } catch (e) {
      // Если данные повреждены, удаляем их
      await _prefs.remove(fullKey);
      await _prefs.remove(timestampKey);
      return null;
    }
  }

  /// Сохраняет результаты поиска в кэш
  Future<void> saveSearchResults(
    String cacheKey,
    FatSecretFoodSearchResponse response,
  ) async {
    final fullKey = '$_searchPrefix$cacheKey';
    final timestampKey = '${fullKey}_timestamp';
    
    final jsonString = jsonEncode(response.toJson());
    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await _prefs.setString(fullKey, jsonString);
    await _prefs.setInt(timestampKey, timestamp);
  }

  /// Получает детальную информацию о продукте из кэша
  Future<FatSecretFoodDetails?> getFoodDetails(String cacheKey) async {
    final fullKey = '$_foodPrefix$cacheKey';
    final timestampKey = '${fullKey}_timestamp';
    
    final cachedData = _prefs.getString(fullKey);
    final cachedTimestamp = _prefs.getInt(timestampKey);
    
    if (cachedData == null || cachedTimestamp == null) {
      return null;
    }
    
    // Проверяем, не истек ли кэш
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (now - cachedTimestamp > _foodCacheTtl) {
      // Удаляем устаревшие данные
      await _prefs.remove(fullKey);
      await _prefs.remove(timestampKey);
      return null;
    }
    
    try {
      final jsonData = jsonDecode(cachedData);
      return FatSecretFoodDetails.fromJson(jsonData);
    } catch (e) {
      // Если данные повреждены, удаляем их
      await _prefs.remove(fullKey);
      await _prefs.remove(timestampKey);
      return null;
    }
  }

  /// Сохраняет детальную информацию о продукте в кэш
  Future<void> saveFoodDetails(
    String cacheKey,
    FatSecretFoodDetails details,
  ) async {
    final fullKey = '$_foodPrefix$cacheKey';
    final timestampKey = '${fullKey}_timestamp';
    
    final jsonString = jsonEncode(details.toJson());
    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await _prefs.setString(fullKey, jsonString);
    await _prefs.setInt(timestampKey, timestamp);
  }

  /// Очищает все данные кэша
  Future<void> clearAll() async {
    final keys = _prefs.getKeys();
    
    for (final key in keys) {
      if (key.startsWith(_searchPrefix) || key.startsWith(_foodPrefix)) {
        await _prefs.remove(key);
      }
    }
  }

  /// Очищает только устаревшие данные
  Future<void> clearExpired() async {
    final keys = _prefs.getKeys();
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    for (final key in keys) {
      if (key.endsWith(_timestampSuffix)) {
        final timestamp = _prefs.getInt(key);
        if (timestamp != null) {
          final dataKey = key.substring(0, key.length - _timestampSuffix.length);
          
          // Определяем TTL в зависимости от типа данных
          int ttl = _searchCacheTtl;
          if (dataKey.startsWith(_foodPrefix)) {
            ttl = _foodCacheTtl;
          }
          
          if (now - timestamp > ttl) {
            // Удаляем устаревшие данные
            await _prefs.remove(dataKey);
            await _prefs.remove(key);
          }
        }
      }
    }
  }

  /// Получает статистику кэша
  Map<String, dynamic> getStats() {
    final keys = _prefs.getKeys();
    int searchCount = 0;
    int foodCount = 0;
    int totalSize = 0;
    
    for (final key in keys) {
      if (key.startsWith(_searchPrefix) && !key.endsWith(_timestampSuffix)) {
        searchCount++;
        final data = _prefs.getString(key);
        if (data != null) {
          totalSize += data.length;
        }
      } else if (key.startsWith(_foodPrefix) && !key.endsWith(_timestampSuffix)) {
        foodCount++;
        final data = _prefs.getString(key);
        if (data != null) {
          totalSize += data.length;
        }
      }
    }
    
    return {
      'searchEntries': searchCount,
      'foodEntries': foodCount,
      'totalSizeBytes': totalSize,
      'totalSizeKB': (totalSize / 1024).toStringAsFixed(2),
    };
  }
}