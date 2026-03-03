import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:nutrition_app/configuration/model/rest_config.dart';
import 'package:nutrition_app/di/interfaces/i_rest_repository.dart';
import 'package:http/http.dart' as http;

class RestRepository implements IRestRepository {
  final IRestConfig config;

  RestRepository({required this.config, String? token}) : _token = token ?? '';

  String get baseApiUrl => config.url;

  String _token = '';
  String get token => _token;

  // Callback для обновления токена
  Future<void> Function()? _onTokenRefreshCallback;

  // Флаг для предотвращения множественных одновременных обновлений токена
  bool _isRefreshingToken = false;
  // Очередь запросов, ожидающих обновления токена
  final List<Completer<void>> _tokenRefreshCompleters = [];

  MapEntry<String, String> get headerAcceptAll => const MapEntry('accept', '*/*');
  MapEntry<String, String> get headerContentJson => const MapEntry('Content-Type', 'application/json');
  MapEntry<String, String> get headerContentMultipart => const MapEntry('Content-Type', 'multipart/form-data');
  MapEntry<String, String> get headerAuthToken => MapEntry('Authorization', 'Bearer $token');

  @override
  void setToken(String value) {
    _token = value;
  }

  @override
  void setOnTokenRefreshCallback(Future<void> Function() callback) {
    _onTokenRefreshCallback = callback;
  }

  // Вспомогательный метод для логирования
  void _logRequest(String method, String url, dynamic body, int statusCode, String response) {
    developer.log('''
$method
$url
${body ?? ''}
<<<=======>>>
$statusCode
$response
    ''');
  }

  // Проверяет, является ли ошибка ошибкой аутентификации (401)
  bool _isAuthenticationError(int statusCode, String responseBody) {
    if (statusCode == 401) {
      return true;
    }
    
    // Дополнительная проверка по содержимому ответа
    try {
      final jsonData = jsonDecode(responseBody);
      if (jsonData is Map<String, dynamic>) {
        final error = jsonData['error']?.toString().toLowerCase();
        final message = jsonData['message']?.toString().toLowerCase();
        if (error?.contains('token') == true || 
            error?.contains('auth') == true ||
            error?.contains('unauthorized') == true ||
            message?.contains('token') == true ||
            message?.contains('auth') == true ||
            message?.contains('unauthorized') == true) {
          return true;
        }
      }
    } catch (e) {
      // Если не JSON, игнорируем
    }
    
    return false;
  }

  // Обновляет токен, обрабатывая race conditions
  Future<void> _refreshTokenIfNeeded() async {
    // Если уже обновляем токен, ждем завершения
    if (_isRefreshingToken) {
      final completer = Completer<void>();
      _tokenRefreshCompleters.add(completer);
      await completer.future;
      return;
    }

    // Если нет callback для обновления токена, ничего не делаем
    if (_onTokenRefreshCallback == null) {
      return;
    }

    _isRefreshingToken = true;
    developer.log('Начинаем обновление токена...');

    try {
      await _onTokenRefreshCallback!();
      developer.log('Токен успешно обновлен');
    } catch (e) {
      developer.log('Ошибка при обновлении токена: $e');
      rethrow;
    } finally {
      _isRefreshingToken = false;
      
      // Разрешаем все ожидающие запросы
      for (final completer in _tokenRefreshCompleters) {
        if (!completer.isCompleted) {
          completer.complete();
        }
      }
      _tokenRefreshCompleters.clear();
    }
  }

  // Основной метод выполнения запросов с обработкой обновления токена
  Future<String?> _executeRequest({
    required String method,
    required String url,
    Map<String, String>? headers,
    dynamic body,
    required int requestTimeout,
    required Future<http.Response> Function() executeRequest,
    bool retryOnAuthError = true,
  }) async {
    // Первая попытка выполнения запроса
    try {
      final response = await executeRequest().timeout(Duration(seconds: requestTimeout));
      final responseBody = utf8.decode(response.bodyBytes);
      
      _logRequest(method, url, body, response.statusCode, responseBody);
      
      if (response.statusCode >= 200 && response.statusCode <= 204) {
        return responseBody;
      }
      
      // Проверяем, является ли ошибка ошибкой аутентификации
      if (retryOnAuthError && _isAuthenticationError(response.statusCode, responseBody)) {
        developer.log('Обнаружена ошибка аутентификации (${response.statusCode}), пытаемся обновить токен...');
        
        try {
          // Пытаемся обновить токен
          await _refreshTokenIfNeeded();
          
          // Повторяем запрос с обновленным токеном
          developer.log('Повторяем запрос после обновления токена...');
          return await _executeRequest(
            method: method,
            url: url,
            headers: headers,
            body: body,
            requestTimeout: requestTimeout,
            executeRequest: executeRequest,
            retryOnAuthError: false, // Не повторяем бесконечно
          );
        } catch (refreshError) {
          developer.log('Не удалось обновить токен: $refreshError');
          // Пробрасываем оригинальную ошибку аутентификации
          throw _apiErrorFromJson(responseBody, response.statusCode);
        }
      }
      
      // Если это не ошибка аутентификации или повторная попытка не нужна
      throw _apiErrorFromJson(responseBody, response.statusCode);
    } catch (e) {
      // Если это TimeoutException или другая ошибка сети
      if (e is TimeoutException) {
        throw Exception('Таймаут запроса: $method $url');
      }
      rethrow;
    }
  }

  Exception _apiErrorFromJson(dynamic data, int statusCode) {
    try {
      // Пытаемся распарсить JSON ошибки
      if (data is String && data.isNotEmpty) {
        try {
          final jsonData = jsonDecode(data);
          if (jsonData is Map<String, dynamic>) {
            final error = jsonData['error']?.toString();
            final message = jsonData['message']?.toString();
            if (error != null && message != null) {
              return Exception('$error: $message (код: $statusCode)');
            } else if (message != null) {
              return Exception('$message (код: $statusCode)');
            } else if (error != null) {
              return Exception('$error (код: $statusCode)');
            }
          }
        } catch (e) {
          // Если не JSON, используем raw строку
        }
      }
      final errorMessage = data.toString();
      return Exception('message: $errorMessage; code: $statusCode');
    } catch (e) {
      return Exception('Неизвестная ошибка (код: $statusCode)');
    }
  }

  @override
  Future<String?> getRequest({required String url, Map<String, String>? headers, int requestTimeout = 30}) async {
    return _executeRequest(
      method: 'GET',
      url: url,
      headers: headers,
      requestTimeout: requestTimeout,
      body: null,
      executeRequest: () async {
        return await http.get(Uri.parse('$baseApiUrl$url'), headers: headers);
      },
    );
  }

  @override
  Future<String?> postRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30}) async {
    return _executeRequest(
      method: 'POST',
      url: url,
      headers: headers,
      body: body,
      requestTimeout: requestTimeout,
      executeRequest: () async {
        return await http.post(
          Uri.parse('$baseApiUrl$url'),
          headers: headers,
          body: jsonEncode(body),
        );
      },
    );
  }

  @override
  Future<String?> putRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30}) async {
    return _executeRequest(
      method: 'PUT',
      url: url,
      headers: headers,
      body: body,
      requestTimeout: requestTimeout,
      executeRequest: () async {
        return await http.put(
          Uri.parse('$baseApiUrl$url'),
          headers: headers,
          body: jsonEncode(body),
        );
      },
    );
  }

  @override
  Future<String?> patchRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30}) async {
    return _executeRequest(
      method: 'PATCH',
      url: url,
      headers: headers,
      body: body,
      requestTimeout: requestTimeout,
      executeRequest: () async {
        return await http.patch(
          Uri.parse('$baseApiUrl$url'),
          headers: headers,
          body: jsonEncode(body),
        );
      },
    );
  }

  @override
  Future<String?> deleteRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30}) async {
    return _executeRequest(
      method: 'DELETE',
      url: url,
      headers: headers,
      body: body,
      requestTimeout: requestTimeout,
      executeRequest: () async {
        return await http.delete(
          Uri.parse('$baseApiUrl$url'),
          headers: headers,
          body: jsonEncode(body),
        );
      },
    );
  }

  @override
  Future<String?> multipartRequest({
    required String url,
    required List<int> bytes,
    Map<String, String>? headers,
    Map<String, String>? body,
    int requestTimeout = 30,
  }) async {
    return _executeRequest(
      method: 'MULTIPART',
      url: url,
      headers: headers,
      body: {'bytes': bytes.length, 'body': body},
      requestTimeout: requestTimeout,
      executeRequest: () async {
        final request = http.MultipartRequest('POST', Uri.parse('$baseApiUrl$url'));
        
        if (headers != null) {
          request.headers.addAll(headers);
        }
        
        if (body != null) {
          request.fields.addAll(body);
        }
        
        request.files.add(http.MultipartFile.fromBytes('file', bytes));
        
        final streamedResponse = await request.send();
        return await http.Response.fromStream(streamedResponse);
      },
    );
  }
}
