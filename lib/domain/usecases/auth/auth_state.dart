import 'package:equatable/equatable.dart';
import 'package:nutrition_app/domain/usecases/auth/login_data.dart';

sealed class AuthState extends Equatable {
  const AuthState({required this.loginData});

  final LoginData loginData;

  @override
  List<Object> get props => [loginData];
}

class AuthStateLoading extends AuthState {
  const AuthStateLoading({required super.loginData});
}

class AuthStateAuthenticated extends AuthState {
  const AuthStateAuthenticated({required super.loginData});
}

class AuthStateUnAuthenticated extends AuthState {
  const AuthStateUnAuthenticated({required super.loginData});
}
