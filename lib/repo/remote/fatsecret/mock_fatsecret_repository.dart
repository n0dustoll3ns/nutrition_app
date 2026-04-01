import 'dart:async';
import 'package:nutrition_app/di/interfaces/i_rest_repository.dart';
import 'package:nutrition_app/domain/models/fatsecret/fatsecret_food.dart';

/// Mock репозиторий для тестирования без реального доступа к FatSecret API
class MockFatSecretRepository implements IRestRepository {
  final bool simulateDelay;
  final bool simulateErrors;
  
  MockFatSecretRepository({
    this.simulateDelay = true,
    this.simulateErrors = false,
  });

  @override
  void setToken(String token) {
    // В mock репозитории токен не используется
  }

  @override
  void setOnTokenRefreshCallback(Future<void> Function() callback) {
    // В mock репозитории обновление токена не поддерживается
  }

  /// Имитирует задержку сети
  Future<void> _simulateNetworkDelay() async {
    if (simulateDelay) {
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  /// Имитирует ошибку сети
  void _simulateErrorIfNeeded() {
    if (simulateErrors) {
      throw Exception('Mock network error');
    }
  }

  /// Генерирует mock данные для поиска продуктов
  List<FatSecretFood> _generateMockFoods(String query) {
    return List.generate(10, (index) {
      final foodId = (1000 + index).toString();
      final foodName = '$query продукт ${index + 1}';
      
      return FatSecretFood(
        foodId: foodId,
        foodName: foodName,
        foodType: 'Generic',
        brandName: 'Mock Brand',
        foodUrl: 'https://example.com/food/$foodId',
        calories: 100.0 + index * 10,
        protein: 5.0 + index,
        fat: 3.0 + index * 0.5,
        carbohydrates: 15.0 + index * 2,
        servingDescription: '1 порция',
        servingSize: 100.0,
        servingUnit: 'g',
      );
    });
  }

  /// Поиск продуктов (mock реализация)
  Future<FatSecretFoodSearchResponse> searchFoods({
    required String query,
    int maxResults = 20,
    int pageNumber = 0,
  }) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();

    final foods = _generateMockFoods(query);
    
    return FatSecretFoodSearchResponse(
      foods: foods,
      maxResults: maxResults,
      pageNumber: pageNumber,
      totalResults: foods.length * 3, // Имитируем больше результатов, чем показано
    );
  }

  /// Получение детальной информации о продукте (mock реализация)
  Future<FatSecretFoodDetails> getFoodDetails(String foodId) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();

    final food = FatSecretFood(
      foodId: foodId,
      foodName: 'Mock продукт $foodId',
      foodType: 'Generic',
      brandName: 'Mock Brand',
      foodUrl: 'https://example.com/food/$foodId',
      calories: 150.0,
      protein: 10.0,
      fat: 5.0,
      carbohydrates: 20.0,
    );

    final servings = [
      FatSecretServing(
        servingId: '1',
        servingDescription: '1 порция (100г)',
        servingSize: 100.0,
        servingUnit: 'g',
        metricServingAmount: '100',
        metricServingUnit: 'g',
        calories: 150.0,
        protein: 10.0,
        fat: 5.0,
        carbohydrates: 20.0,
      ),
      FatSecretServing(
        servingId: '2',
        servingDescription: '1 чашка (240мл)',
        servingSize: 240.0,
        servingUnit: 'ml',
        metricServingAmount: '240',
        metricServingUnit: 'ml',
        calories: 120.0,
        protein: 8.0,
        fat: 4.0,
        carbohydrates: 15.0,
      ),
    ];

    return FatSecretFoodDetails(
      food: food,
      servings: servings,
    );
  }

  /// Добавление записи в дневник питания (mock реализация)
  Future<void> addFoodEntry({
    required String foodId,
    required String foodName,
    required double servingAmount,
    required String servingUnit,
    required DateTime date,
    required String mealType,
  }) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();
    
    // В mock реализации просто логируем операцию
    print('''
Mock: Добавлена запись в дневник:
- Продукт: $foodName ($foodId)
- Количество: $servingAmount $servingUnit
- Дата: $date
- Прием пищи: $mealType
''');
  }

  // Реализация методов интерфейса IRestRepository для совместимости

  @override
  Future<String?> getRequest({
    required String url,
    Map<String, String>? headers,
    int requestTimeout = 30,
  }) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();
    
    return jsonEncode({
      'status': 'success',
      'message': 'Mock GET response',
      'url': url,
    });
  }

  @override
  Future<String?> postRequest({
    required String url,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    int requestTimeout = 30,
  }) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();
    
    return jsonEncode({
      'status': 'success',
      'message': 'Mock POST response',
      'url': url,
      'body': body,
    });
  }

  @override
  Future<String?> putRequest({
    required String url,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    int requestTimeout = 30,
  }) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();
    
    return jsonEncode({
      'status': 'success',
      'message': 'Mock PUT response',
      'url': url,
      'body': body,
    });
  }

  @override
  Future<String?> patchRequest({
    required String url,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    int requestTimeout = 30,
  }) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();
    
    return jsonEncode({
      'status': 'success',
      'message': 'Mock PATCH response',
      'url': url,
      'body': body,
    });
  }

  @override
  Future<String?> deleteRequest({
    required String url,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    int requestTimeout = 30,
  }) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();
    
    return jsonEncode({
      'status': 'success',
      'message': 'Mock DELETE response',
      'url': url,
      'body': body,
    });
  }

  @override
  Future<String?> multipartRequest({
    required String url,
    required List<int> bytes,
    Map<String, String>? headers,
    Map<String, String>? body,
    int requestTimeout = 30,
  }) async {
    await _simulateNetworkDelay();
    _simulateErrorIfNeeded();
    
    return jsonEncode({
      'status': 'success',
      'message': 'Mock MULTIPART response',
      'url': url,
      'file_size': bytes.length,
      'body': body,
    });
  }
}

// Вспомогательная функция для JSON кодирования
String jsonEncode(Map<String, dynamic> data) {
  final buffer = StringBuffer();
  buffer.write('{');
  
  final entries = data.entries.toList();
  for (int i = 0; i < entries.length; i++) {
    final entry = entries[i];
    buffer.write('"${entry.key}": ');
    
    if (entry.value is String) {
      buffer.write('"${entry.value}"');
    } else if (entry.value is num || entry.value is bool) {
      buffer.write(entry.value);
    } else if (entry.value is Map) {
      buffer.write(jsonEncode(Map<String, dynamic>.from(entry.value as Map)));
    } else if (entry.value is List) {
      buffer.write('[');
      final list = entry.value as List;
      for (int j = 0; j < list.length; j++) {
        if (list[j] is Map) {
          buffer.write(jsonEncode(Map<String, dynamic>.from(list[j] as Map)));
        } else if (list[j] is String) {
          buffer.write('"${list[j]}"');
        } else {
          buffer.write(list[j]);
        }
        if (j < list.length - 1) buffer.write(', ');
      }
      buffer.write(']');
    } else {
      buffer.write('"${entry.value}"');
    }
    
    if (i < entries.length - 1) buffer.write(', ');
  }
  
  buffer.write('}');
  return buffer.toString();
}