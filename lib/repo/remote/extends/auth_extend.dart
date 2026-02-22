import 'dart:convert';

import 'package:nutrition_app/domain/usecases/auth/login_data.dart';
import 'package:nutrition_app/repo/remote/rest_repository.dart';

extension AuthExt on RestRepository {
  Future<LoginData> signIn({required String email, required String password}) async {
    final res = await postRequest(
      url: '/api/sign_in',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken, headerContentJson]),
      body: {"email": email, "password": password},
    );
    if (res == null) throw Exception('не удалось получить данные');
    try {
      return LoginData.fromJson(jsonDecode(res)['tokens']);
    } catch (e) {
      throw Exception('не удалось получить данные ${e.toString()}');
    }
  }

  Future<LoginData> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    final res = await postRequest(
      url: '/api/sign_up',
      headers: Map.fromEntries([headerAcceptAll, headerAuthToken, headerContentJson]),
      body: {"email": email, "firstName": firstName, "lastName": lastName, "password": password, "phone": phone, "isActive": true},
    );
    if (res == null) throw Exception('не удалось получить данные');
    try {
      return LoginData.fromJson(jsonDecode(res)['tokens']);
    } catch (e) {
      throw Exception('не удалось получить данные ${e.toString()}');
    }
  }
}
