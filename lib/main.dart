import 'package:flutter/material.dart';
import 'package:nested/nested.dart';
import 'package:nutrition_app/configuration/model/rest_config.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/domain/usecases/auth/login_data.dart';
import 'package:nutrition_app/repo/local/local_repository.dart';
import 'package:nutrition_app/repo/remote/rest_repository.dart';
import 'package:nutrition_app/ui/screens/auth/view.dart';
import 'package:nutrition_app/ui/screens/home/view.dart';
import 'package:nutrition_app/ui/services/snackbar_service.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  MainApp({super.key});

  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  List<SingleChildStatelessWidget> get _services {
    final localRepository = LocalRepository();
    final remoteRepo = RestRepository(config: DevRestConfig());
    final snackBarService = SnackBarService(_scaffoldMessengerKey);
    return [
      Provider<RestRepository>(create: (context) => remoteRepo),
      Provider<LocalRepository>(create: (context) => localRepository),
      ChangeNotifierProvider(
        create: (context) => DIManager(localRepository: localRepository, remoteRepository: remoteRepo, snackBarService: snackBarService),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: _services,
      builder: (context, child) {
        return ValueListenableBuilder(
          valueListenable: context.read<DIManager>().authUseCase.authState,
          builder: (context, value, child) {
            final isAuthorized = value.loginData != LoginData.empty();
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: _scaffoldMessengerKey,
              home: !isAuthorized ? const AuthView() : const HomeView(),
            );
          },
        );
      },
    );
  }
}
