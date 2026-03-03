import 'package:flutter/foundation.dart';
import 'package:nutrition_app/domain/usecases/auth/auth.dart';

import 'package:nutrition_app/repo/local/local_repository.dart';
import 'package:nutrition_app/repo/remote/rest_repository.dart';
import 'package:nutrition_app/ui/services/snackbar_service.dart';

class DIManager with ChangeNotifier {
  final LocalRepository localRepository;
  final RestRepository remoteRepository;
  final SnackBarService snackBarService;
  late final AuthUseCase authUseCase;

  DIManager({required this.localRepository, required this.remoteRepository, required this.snackBarService}) {
    authUseCase = AuthUseCase(this);
    
    // Устанавливаем callback для обновления токена
    remoteRepository.setOnTokenRefreshCallback(() async {
      await authUseCase.refreshToken();
    });
  }
}
