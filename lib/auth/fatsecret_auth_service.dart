import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:nutrition_app/configuration/model/fatsecret_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Сервис аутентификации с FatSecret через OAuth 2.0 Implicit Flow
class FatSecretAuthService {
  final IFatSecretConfig config;
  final SharedPreferences _prefs;

  static const String _accessTokenKey = 'fatsecret_access_token';
  static const String _tokenExpiryKey = 'fatsecret_token_expiry';
  static const String _stateKey = 'fatsecret_auth_state';

  FatSecretAuthService({
    required this.config,
    required SharedPreferences prefs,
  }) : _prefs = prefs;

  /// Получает текущий access token (если есть и не истек)
  String? get accessToken {
    final token = _prefs.getString(_accessTokenKey);
    final expiry = _prefs.getInt(_tokenExpiryKey);
    
    if (token == null || expiry == null) {
      return null;
    }
    
    // Проверяем, не истек ли токен (оставляем запас 60 секунд)
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (now >= expiry - 60) {
      return null;
    }
    
    return token;
  }

  /// Проверяет, авторизован ли пользователь
  bool get isAuthenticated => accessToken != null;

  /// Генерирует случайную строку для state параметра
  String _generateState() {
    final random = Random.secure();
    final values = List<int>.generate(32, (i) => random.nextInt(256));
    return base64Url.encode(values);
  }

  /// Создает URL для авторизации через Implicit Flow
  String _buildAuthUrl(String state) {
    final params = {
      'response_type': 'token',
      'client_id': config.consumerKey,
      'redirect_uri': config.redirectUrl,
      'state': state,
      'scope': 'basic',
    };

    final queryString = params.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return '${config.oauthUrl}?$queryString';
  }

  /// Извлекает access token из URL callback
  Map<String, String>? _extractTokenFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      
      // Проверяем, что это наш redirect URL
      if (!uri.toString().startsWith(config.redirectUrl)) {
        return null;
      }

      // В Implicit Flow токен передается в fragment
      final fragment = uri.fragment;
      if (fragment.isEmpty) {
        return null;
      }

      final params = Uri.splitQueryString(fragment);
      final accessToken = params['access_token'];
      final expiresIn = params['expires_in'];
      final state = params['state'];
      
      if (accessToken == null || expiresIn == null || state == null) {
        return null;
      }

      return {
        'access_token': accessToken,
        'expires_in': expiresIn,
        'state': state,
      };
    } catch (e) {
      if (kDebugMode) {
        print('Ошибка при извлечении токена: $e');
      }
      return null;
    }
  }

  /// Сохраняет токен в SharedPreferences
  Future<void> _saveToken(String token, int expiresIn) async {
    final expiryTime = DateTime.now()
        .add(Duration(seconds: expiresIn))
        .millisecondsSinceEpoch ~/ 1000;
    
    await _prefs.setString(_accessTokenKey, token);
    await _prefs.setInt(_tokenExpiryKey, expiryTime);
  }

  /// Запускает процесс авторизации через WebView
  Future<bool> authenticateWithWebView({
    required WebViewController webViewController,
    required void Function(String) onUrlChanged,
  }) async {
    final completer = Completer<bool>();
    final state = _generateState();
    
    // Сохраняем state для проверки
    await _prefs.setString(_stateKey, state);
    
    final authUrl = _buildAuthUrl(state);
    
    // Настраиваем WebView для перехвата callback
    webViewController.setNavigationDelegate(
      NavigationDelegate(
        onUrlChange: (UrlChange change) {
          if (change.url != null) {
            onUrlChanged(change.url!);
            
            // Проверяем, не это ли callback URL
            if (change.url!.startsWith(config.redirectUrl)) {
              final tokenData = _extractTokenFromUrl(change.url!);
              if (tokenData != null) {
                final savedState = _prefs.getString(_stateKey);
                if (savedState == tokenData['state']) {
                  // State совпадает, сохраняем токен
                  final expiresIn = int.tryParse(tokenData['expires_in'] ?? '0') ?? 3600;
                  _saveToken(tokenData['access_token']!, expiresIn)
                      .then((_) => completer.complete(true))
                      .catchError((e) => completer.completeError(e));
                } else {
                  completer.completeError(Exception('Invalid state parameter'));
                }
              } else {
                completer.completeError(Exception('Failed to extract token from URL'));
              }
            }
          }
        },
        onNavigationRequest: (request) {
          return NavigationDecision.navigate;
        },
      ),
    );
    
    // Загружаем страницу авторизации
    await webViewController.loadRequest(Uri.parse(authUrl));
    
    return completer.future;
  }

  /// Запускает процесс авторизации через браузер устройства
  Future<bool> authenticateWithBrowser() async {
    final state = _generateState();
    await _prefs.setString(_stateKey, state);
    
    final authUrl = _buildAuthUrl(state);
    
    try {
      final launched = await launchUrl(
        Uri.parse(authUrl),
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched) {
        throw Exception('Не удалось открыть браузер для авторизации');
      }
      
      // В реальном приложении здесь нужно было бы настроить deep linking
      // для перехвата callback. Для простоты возвращаем true и предполагаем,
      // что токен будет получен через deep link.
      return true;
    } catch (e) {
      throw Exception('Ошибка при запуске браузера: $e');
    }
  }

  /// Выход из системы (удаление токена)
  Future<void> logout() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_tokenExpiryKey);
    await _prefs.remove(_stateKey);
  }

  /// Обновляет токен (в Implicit Flow нужно заново авторизоваться)
  Future<bool> refreshToken() async {
    // В Implicit Flow нельзя обновить токен без повторной авторизации
    // Просто удаляем старый токен
    await logout();
    return false;
  }
}