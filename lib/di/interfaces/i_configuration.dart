import 'package:nutrition_app/configuration/model/environment_model.dart';
import 'package:nutrition_app/di/interfaces/i_environment.dart';

abstract class IConfiguration {
  String get apiRoot;

  int get requestTimeout;

  EnvironmentType get environment;

  EnvironmentModel get environmentModel;

  String get environmentName;

  Future<void> init({required EnvironmentType environment});
}
