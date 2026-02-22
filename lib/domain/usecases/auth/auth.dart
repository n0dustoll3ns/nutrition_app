import 'package:flutter/material.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/domain/usecases/auth/auth_state.dart';
import 'package:nutrition_app/domain/usecases/auth/login_data.dart';
import 'package:nutrition_app/repo/local/authorized_user_repo_extension.dart';
import 'package:nutrition_app/repo/remote/extends/auth_extend.dart';

class AuthUseCase {
  final DiManager diManager;

  AuthUseCase(this.diManager) {
    _init();
  }

  ValueNotifier<AuthState> authState = ValueNotifier(AuthStateLoading(loginData: LoginData.empty()));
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

  Future<void> login({required String username, required String password}) async {
    final res = await diManager.remoteRepository.signIn(email: username, password: password);
    await setLoginData(res);
  }

  Future<void> logout() async {
    if (!loginData.isEmpty) {
      // await restRepository.signIn(email: r,password: );
    }

    setLoginData(LoginData.empty());
  }
}
