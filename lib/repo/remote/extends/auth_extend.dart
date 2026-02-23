import 'dart:convert';

import 'package:nutrition_app/domain/models/auth/tokens_response.dart';
import 'package:nutrition_app/domain/user.dart';
import 'package:nutrition_app/repo/remote/rest_repository.dart';

extension AuthExt on RestRepository {
  // Регистрация нового пользователя
  Future<TokensResponse> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    final res = await postRequest(
      url: '/api/v1/auth/register',
      headers: Map.fromEntries([headerAcceptAll, headerContentJson]),
      body: {
        'email': email,
        'password': password,
        'first_name': firstName,
        'last_name': lastName,
      },
    );
    if (res == null) throw Exception('Не удалось зарегистрироваться');
    try {
      return TokensResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при регистрации: ${e.toString()}');
    }
  }

  // Вход в систему
  Future<TokensResponse> login({
    required String email,
    required String password,
  }) async {
    final res = await postRequest(
      url: '/api/v1/auth/login',
      headers: Map.fromEntries([headerAcceptAll, headerContentJson]),
      body: {'email': email, 'password': password},
    );
    if (res == null) throw Exception('Не удалось войти в систему');
    try {
      return TokensResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при входе: ${e.toString()}');
    }
  }

  // Выход из системы
  Future<void> logout() async {
    final res = await postRequest(
      url: '/api/v1/auth/logout',
      headers: Map.fromEntries([
        headerAcceptAll,
        headerAuthToken,
        headerContentJson,
      ]),
    );
    if (res == null) throw Exception('Не удалось выйти из системы');
  }

  // Обновление access токена
  Future<TokensResponse> refreshToken({required String refreshToken}) async {
    final res = await postRequest(
      url: '/api/v1/auth/refresh',
      headers: Map.fromEntries([headerAcceptAll, headerContentJson]),
      body: {'refresh_token': refreshToken},
    );
    if (res == null) throw Exception('Не удалось обновить токен');
    try {
      return TokensResponse.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception('Ошибка при обновлении токена: ${e.toString()}');
    }
  }

  // Запрос сброса пароля
  Future<void> requestPasswordReset({required String email}) async {
    final res = await postRequest(
      url: '/api/v1/auth/password-reset-request',
      headers: Map.fromEntries([headerAcceptAll, headerContentJson]),
      body: {'email': email},
    );
    if (res == null)
      throw Exception('Не удалось отправить запрос на сброс пароля');
  }

  // Подтверждение сброса пароля
  Future<void> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {
    final res = await postRequest(
      url: '/api/v1/auth/password-reset-confirm',
      headers: Map.fromEntries([headerAcceptAll, headerContentJson]),
      body: {'token': token, 'new_password': newPassword},
    );
    if (res == null) throw Exception('Не удалось подтвердить сброс пароля');
  }

  // Получение информации о текущем пользователе
  Future<User> getCurrentUser() async {
    final res = await getRequest(
      url: '/api/v1/protected/me',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken]),
    );
    if (res == null)
      throw Exception('Не удалось получить информацию о пользователе');
    try {
      return User.fromJson(jsonDecode(res));
    } catch (e) {
      throw Exception(
        'Ошибка при получении информации о пользователе: ${e.toString()}',
      );
    }
  }
}
