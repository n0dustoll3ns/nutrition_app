import 'package:flutter/foundation.dart';
import 'package:nutrition_app/domain/usecases/auth/auth.dart';

import 'package:nutrition_app/repo/local/local_repository.dart';
import 'package:nutrition_app/repo/remote/rest_repository.dart';
import 'package:nutrition_app/ui/services/snackbar_service.dart';

class DiManager with ChangeNotifier {
  final LocalRepository localRepository;
  final RestRepository remoteRepository;
  final SnackBarService snackBarService;

  DiManager({required this.localRepository, required this.remoteRepository, required this.snackBarService});

  late final AuthUseCase authUseCase = AuthUseCase(this);
}
