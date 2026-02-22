import 'dart:convert';

import 'package:nutrition_app/domain/usecases/auth/login_data.dart';
import 'package:nutrition_app/repo/local/local_repository.dart';

extension AuthUserExtension on LocalRepository {
  String get _key => 'authUser';
  Future<LoginData?> getSavedLoginData() async {
    final encoded = await read(_key);
    return encoded != null ? LoginData.fromJson(jsonDecode(encoded)) : null;
  }

  Future<void> saveToken(LoginData token) async {
    (await prefs).setString(_key, json.encode(token.toJson()));
  }
}
