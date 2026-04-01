import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;
import 'package:nutrition_app/auth/fatsecret_auth_service.dart';
import 'package:nutrition_app/configuration/model/fatsecret_config.dart';
import 'package:nutrition_app/di/interfaces/i_rest_repository.dart';
import 'package:nutrition_app/domain/models/fatsecret/fatsecret_food.dart';
import 'package:nutrition_app/repo/cache/food_cache.dart';

/// Репозиторий для работы с FatSecret API
class FatSecretRepository implements IRestRepository {
  final IFatSecretConfig config;
  final FatSecretAuthService authService;
  final FoodCache foodCache;

  FatSecretRepository({
    required this.config,
    required this.authService,
    required this.foodCache,
  });

  String? _token;
  
  @override
  void setToken(String token) {
    _token = token;
  }

  @override
  void setOnTokenRefreshCallback(Future<void> Function() callback) {
    // В FatSecret OAuth 2.0 Implicit Flow токен нельзя обновить без повторной авторизации
    // Поэтому просто игнорируем callback
  }

  /// Получает текущий токен (из authService или установленный вручную)
  String? get _currentToken {
    return _token ?? authService.accessToken;
  }

  /// Проверяет, авторизован ли пользователь
  bool get isAuthenticated => _currentToken != null;

  /// Создает базовые заголовки для запросов
  Map<String, String> _createBaseHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/x-www-form-urlencoded',
    };

    final token = _currentToken;
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// Создает параметры запроса для FatSecret API
  Map<String, String> _createRequestParams({
    required String method,
    Map<String, dynamic>? additionalParams,
  }) {
    final params = <String, String>{
      'method': method,
      'format': 'json',
    };

    if (additionalParams != null) {
      for (final entry in additionalParams.entries) {
        if (entry.value != null) {
          params[entry.key] = entry.value.toString();
        }
      }
    }

    return params;
  }

  /// Выполняет запрос к FatSecret API
  Future<Map<String, dynamic>> _executeRequest({
    required String method,
    Map<String, dynamic>? params,
    int requestTimeout = 30,
  }) async {
    if (!isAuthenticated) {
      throw Exception('Пользователь не авторизован. Сначала выполните аутентификацию.');
    }

    final url = Uri.parse(config.apiUrl);
    final headers = _createBaseHeaders();
    final requestParams = _createRequestParams(
      method: method,
      additionalParams: params,
    );

    developer.log('''
FatSecret API Request:
Method: $method
URL: $url
Params: $requestParams
Headers: $headers
''');

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: requestParams,
      ).timeout(Duration(seconds: requestTimeout));

      final responseBody = utf8.decode(response.bodyBytes);
      
      developer.log('''
FatSecret API Response:
Status: ${response.statusCode}
Body: $responseBody
''');

      if (response.statusCode >= 200 && response.statusCode <= 204) {
        final jsonData = jsonDecode(responseBody);
        
        // Проверяем наличие ошибки в ответе
        if (jsonData is Map<String, dynamic> && jsonData.containsKey('error')) {
          final error = jsonData['error'];
          throw Exception('FatSecret API Error: ${error['message']} (code: ${error['code']})');
        }
        
        return jsonData;
      } else {
        throw Exception('HTTP Error ${response.statusCode}: $responseBody');
      }
    } on TimeoutException {
      throw Exception('Таймаут запроса к FatSecret API');
    } catch (e) {
      developer.log('Ошибка при выполнении запроса к FatSecret API: $e');
      rethrow;
    }
  }

  /// Поиск продуктов
  Future<FatSecretFoodSearchResponse> searchFoods({
    required String query,
    int maxResults = 20,
    int pageNumber = 0,
  }) async {
    // Проверяем кэш
    final cacheKey = 'search_${query}_${maxResults}_$pageNumber';
    final cached = await foodCache.getSearchResults(cacheKey);
    if (cached != null) {
      return cached;
    }

    final response = await _executeRequest(
      method: 'foods.search',
      params: {
        'search_expression': query,
        'max_results': maxResults,
        'page_number': pageNumber,
      },
    );

    final searchResponse = FatSecretFoodSearchResponse.fromJson(response);
    
    // Сохраняем в кэш
    await foodCache.saveSearchResults(cacheKey, searchResponse);
    
    return searchResponse;
  }

  /// Получение детальной информации о продукте
  Future<FatSecretFoodDetails> getFoodDetails(String foodId) async {
    // Проверяем кэш
    final cacheKey = 'food_$foodId';
    final cached = await foodCache.getFoodDetails(cacheKey);
    if (cached != null) {
      return cached;
    }

    final response = await _executeRequest(
      method: 'food.get',
      params: {'food_id': foodId},
    );

    final foodDetails = FatSecretFoodDetails.fromJson(response);
    
    // Сохраняем в кэш
    await foodCache.saveFoodDetails(cacheKey, foodDetails);
    
    return foodDetails;
  }

  /// Добавление записи в дневник питания
  Future<void> addFoodEntry({
    required String foodId,
    required String foodName,
    required double servingAmount,
    required String servingUnit,
    required DateTime date,
    required String mealType, // breakfast, lunch, dinner, snack
  }) async {
    await _executeRequest(
      method: 'food_entries.create',
      params: {
        'food_id': foodId,
        'food_entry_name': foodName,
        'serving_amount': servingAmount,
        'serving_unit': servingUnit,
        'date': _formatDate(date),
        'meal': mealType,
      },
    );
  }

  /// Форматирует дату для FatSecret API
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Реализация методов интерфейса IRestRepository
  // Эти методы не используются напрямую для FatSecret API,
  // но должны быть реализованы для совместимости

  @override
  Future<String?> getRequest({
    required String url,
    Map<String, String>? headers,
    int requestTimeout = 30,
  }) async {
    throw UnimplementedError('FatSecret API использует только POST запросы с параметрами');
  }

  @override
  Future<String?> postRequest({
    required String url,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    int requestTimeout = 30,
  }) async {
    // Для совместимости можно преобразовать body в параметры
    if (body != null && body.containsKey('method')) {
      final method = body['method'] as String;
      final params = Map<String, dynamic>.from(body);
      params.remove('method');
      
      final response = await _executeRequest(
        method: method,
        params: params,
        requestTimeout: requestTimeout,
      );
      
      return jsonEncode(response);
    }
    
    throw UnimplementedError('Для FatSecret API используйте специализированные методы');
  }

  @override
  Future<String?> putRequest({
    required String url,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    int requestTimeout = 30,
  }) async {
    throw UnimplementedError('FatSecret API не поддерживает PUT запросы');
  }

  @override
  Future<String?> patchRequest({
    required String url,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    int requestTimeout = 30,
  }) async {
    throw UnimplementedError('FatSecret API не поддерживает PATCH запросы');
  }

  @override
  Future<String?> deleteRequest({
    required String url,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    int requestTimeout = 30,
  }) async {
    throw UnimplementedError('FatSecret API не поддерживает DELETE запросы напрямую');
  }

  @override
  Future<String?> multipartRequest({
    required String url,
    required List<int> bytes,
    Map<String, String>? headers,
    Map<String, String>? body,
    int requestTimeout = 30,
  }) async {
    throw UnimplementedError('FatSecret API не поддерживает multipart запросы');
  }
}