import 'dart:convert';
import 'dart:developer';

import 'package:nutrition_app/configuration/model/rest_config.dart';
import 'package:nutrition_app/di/interfaces/i_rest_repository.dart';
import 'package:http/http.dart' as http;

class RestRepository implements IRestRepository {
  final IRestConfig config;

  RestRepository({required this.config, String? token}) : _token = token ?? '';

  String get baseApiUrl => config.url;

  String _token = '';
  String get token => _token;

  MapEntry<String, String> get headerAcceptAll => const MapEntry('accept', '*/*');
  MapEntry<String, String> get headerContentJson => const MapEntry('Content-Type', 'application/json');
  MapEntry<String, String> get headerContentMultipart => const MapEntry('Content-Type', 'multipart/form-data');
  MapEntry<String, String> get headerAuthToken => MapEntry('Authorization', 'Bearer $token');

  @override
  void setToken(String value) {
    _token = value;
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
    final res = await http.get(Uri.parse('$baseApiUrl$url'), headers: headers).timeout(Duration(seconds: requestTimeout));

    final resultStr = utf8.decode(res.bodyBytes);
    log('''
GET
$url
<<<=======>>>
${res.statusCode}
$resultStr
    ''');
    if (res.statusCode < 200 || res.statusCode > 204) {
      throw _apiErrorFromJson(resultStr, res.statusCode);
    }

    return resultStr;
  }

  @override
  Future<String?> postRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30}) async {
      final res = await http.post(Uri.parse('$baseApiUrl$url'), headers: headers, body: jsonEncode(body)).timeout(Duration(seconds: requestTimeout));

      final resultStr = utf8.decode(res.bodyBytes);
      log('''
POST
$url
$body
<<<=======>>>
${res.statusCode}
$resultStr
    ''');

      if (res.statusCode < 200 || res.statusCode > 204) {
        throw _apiErrorFromJson(resultStr, res.statusCode);
      }
      return resultStr;
  }

  @override
  Future<String?> putRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30}) async {
    final res = await http.put(Uri.parse('$baseApiUrl$url'), headers: headers, body: jsonEncode(body)).timeout(Duration(seconds: requestTimeout));

    final resultStr = utf8.decode(res.bodyBytes);
    log('''
PUT
$url
$body
<<<=======>>>
${res.statusCode}
$resultStr
    ''');
    if (res.statusCode < 200 || res.statusCode > 204) {
      throw _apiErrorFromJson(resultStr, res.statusCode);
    }
    return resultStr;
  }

  @override
  Future<String?> patchRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30}) async {
    final res = await http.patch(Uri.parse('$baseApiUrl$url'), headers: headers, body: jsonEncode(body)).timeout(Duration(seconds: requestTimeout));

    final resultStr = utf8.decode(res.bodyBytes);
    log('''
PATCH
$url
$body
<<<=======>>>
${res.statusCode}
$resultStr
    ''');
    if (res.statusCode < 200 || res.statusCode > 204) {
      throw _apiErrorFromJson(resultStr, res.statusCode);
    }
    return resultStr;
  }

  @override
  Future<String?> deleteRequest({required String url, Map<String, String>? headers, Map<String, dynamic>? body, int requestTimeout = 30}) async {
    final res = await http.delete(Uri.parse('$baseApiUrl$url'), headers: headers, body: jsonEncode(body)).timeout(Duration(seconds: requestTimeout));

    final resultStr = utf8.decode(res.bodyBytes);
    log('''
DELETE
$url
$body
<<<=======>>>
${res.statusCode}
$resultStr
    ''');
    if (res.statusCode < 200 || res.statusCode > 204) {
      throw _apiErrorFromJson(resultStr, res.statusCode);
    }
    return resultStr;
  }

  @override
  Future<String?> multipartRequest({
    required String url,
    required List<int> bytes,
    Map<String, String>? headers,
    Map<String, String>? body,
    int requestTimeout = 30,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseApiUrl$url'));

    request.headers.addAll(headers ?? {});
    request.fields.addAll(body ?? {});
    request.files.add(http.MultipartFile.fromBytes('file', bytes));

    final res = await http.Response.fromStream(await request.send()).timeout(Duration(seconds: requestTimeout));

    final resultStr = utf8.decode(res.bodyBytes);
    log('''
MULTIPART
$url
$headers
$body
$bytes
<<<=======>>>
${res.statusCode}
$resultStr
    ''');
    if (res.statusCode < 200 || res.statusCode > 204) {
      throw _apiErrorFromJson(resultStr, res.statusCode);
    }
    return resultStr;
  }
}
