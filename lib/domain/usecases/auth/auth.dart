import 'package:flutter/material.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/domain/models/auth/tokens_response.dart';
import 'package:nutrition_app/domain/usecases/auth/auth_state.dart';
import 'package:nutrition_app/domain/usecases/auth/login_data.dart';
import 'package:nutrition_app/repo/local/authorized_user_repo_extension.dart';
import 'package:nutrition_app/repo/remote/extends/auth_extend.dart';

class AuthUseCase {
  final DIManager diManager;

  AuthUseCase(this.diManager) {
    _init();
  }

  final ValueNotifier<AuthState> authState = ValueNotifier(AuthStateLoading(loginData: LoginData.empty()));
  LoginData get loginData => authState.value.loginData;

  Future<void> _init() async {
    final loginDataFromLocalStorage = (await diManager.localRepository.getSavedLoginData()) ?? LoginData.empty();
    _changeAuthState(loginDataFromLocalStorage);
  }

  void _changeAuthState(LoginData loginData) {
    if (loginData.isEmpty) {
      authState.value = AuthStateUnAuthenticated(loginData: loginData);
    } else {
      authState.value = AuthStateAuthenticated(loginData: loginData);
    }
    diManager.remoteRepository.setToken(loginData.bearerToken);
  }

  Future<void> setLoginData(LoginData loginData) async {
    _changeAuthState(loginData);
    await diManager.localRepository.saveToken(loginData);
  }

  // Конвертирует TokensResponse в LoginData
  LoginData _tokensToLoginData(TokensResponse tokens) {
    return LoginData(bearerToken: tokens.accessToken, additionalProp2: tokens.refreshToken, additionalProp3: '');
  }

  Future<bool> login({required String username, required String password}) async {
    try {
      final tokens = await diManager.remoteRepository.login(email: username, password: password);
      final loginData = _tokensToLoginData(tokens);
      await setLoginData(loginData);
      return true;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> register({required String email, required String password, required String firstName, required String lastName}) async {
    try {
      final tokens = await diManager.remoteRepository.register(email: email, password: password, firstName: firstName, lastName: lastName);
      final loginData = _tokensToLoginData(tokens);
      await setLoginData(loginData);
      return true;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    if (!loginData.isEmpty) {
      try {
        await diManager.remoteRepository.logout();
      } catch (e) {
        // Игнорируем ошибки при выходе, так как токен может быть уже невалидным
      }
    }

    setLoginData(LoginData.empty());
  }

  Future<void> refreshToken() async {
    if (loginData.isEmpty || loginData.additionalProp2?.isEmpty != false) {
      throw Exception('Нет refresh токена для обновления');
    }

    final tokens = await diManager.remoteRepository.refreshToken(refreshToken: loginData.additionalProp2!);
    final newLoginData = _tokensToLoginData(tokens);
    await setLoginData(newLoginData);
  }
}
