import 'package:flutter/material.dart';
import 'package:nutrition_app/di/di_manager.dart';

class AuthViewModel with ChangeNotifier {
  final DIManager diManager;

  AuthViewModel({required this.diManager});

  // Состояние загрузки
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Поля для входа
  String _loginEmail = '';
  String _loginPassword = '';

  String get loginEmail => _loginEmail;
  String get loginPassword => _loginPassword;

  void setLoginEmail(String value) {
    _loginEmail = value.trim();
  }

  void setLoginPassword(String value) {
    _loginPassword = value;
  }

  // Поля для регистрации
  String _registerEmail = '';
  String _registerPassword = '';
  String _registerFirstName = '';
  String _registerLastName = '';
  String _confirmPassword = '';

  String get registerEmail => _registerEmail;
  String get registerPassword => _registerPassword;
  String get registerFirstName => _registerFirstName;
  String get registerLastName => _registerLastName;
  String get confirmPassword => _confirmPassword;

  void setRegisterEmail(String value) {
    _registerEmail = value.trim();
  }

  void setRegisterPassword(String value) {
    _registerPassword = value;
  }

  void setRegisterFirstName(String value) {
    _registerFirstName = value.trim();
  }

  void setRegisterLastName(String value) {
    _registerLastName = value.trim();
  }

  void setConfirmPassword(String value) {
    _confirmPassword = value;
  }

  // Валидация для входа
  String? validateLoginEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите email';
    }
    if (!value.contains('@')) {
      return 'Введите корректный email';
    }
    return null;
  }

  String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите пароль';
    }
    if (value.length < 6) {
      return 'Пароль должен быть не менее 6 символов';
    }
    return null;
  }

  // Валидация для регистрации
  String? validateRegisterFirstName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите имя';
    }
    return null;
  }

  String? validateRegisterLastName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите фамилию';
    }
    return null;
  }

  String? validateRegisterEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите email';
    }
    if (!value.contains('@')) {
      return 'Введите корректный email';
    }
    return null;
  }

  String? validateRegisterPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите пароль';
    }
    if (value.length < 6) {
      return 'Пароль должен быть не менее 6 символов';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Пароль должен содержать хотя бы одну заглавную букву';
    }
    if (!value.contains(RegExp(r'[!@#\$%^&*(),.?"{}|<>]'))) {
      return 'Пароль должен содержать хотя бы один специальный символ (!@#\$%^&* и т.д.)';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Подтвердите пароль';
    }
    return null;
  }

  // Бизнес-логика входа
  Future<void> login() async {
    // Валидация полей
    final emailError = validateLoginEmail(_loginEmail);
    final passwordError = validateLoginPassword(_loginPassword);

    if (emailError != null || passwordError != null) {
      diManager.snackBarService.showError('Пожалуйста, исправьте ошибки в форме');
      return;
    }

    setLoading(true);

    try {
      final success = await diManager.authUseCase.login(username: _loginEmail, password: _loginPassword);
      
      if (success) {
        // Показываем уведомление об успешном входе
        diManager.snackBarService.showSuccess('Вход выполнен успешно!');
        
        // Очищаем поля входа после успешного входа
        clearLoginFields();
      }
    } catch (e) {
      diManager.snackBarService.showError('Ошибка входа: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  // Бизнес-логика регистрации
  Future<void> register() async {
    // Валидация полей
    final firstNameError = validateRegisterFirstName(_registerFirstName);
    final lastNameError = validateRegisterLastName(_registerLastName);
    final emailError = validateRegisterEmail(_registerEmail);
    final passwordError = validateRegisterPassword(_registerPassword);
    final confirmPasswordError = validateConfirmPassword(_confirmPassword);

    if (firstNameError != null || lastNameError != null || emailError != null || passwordError != null || confirmPasswordError != null) {
      diManager.snackBarService.showError('Пожалуйста, исправьте ошибки в форме');
      return;
    }

    if (_registerPassword != _confirmPassword) {
      diManager.snackBarService.showError('Пароли не совпадают');
      return;
    }

    setLoading(true);

    try {
      final success = await diManager.authUseCase.register(
        email: _registerEmail,
        password: _registerPassword,
        firstName: _registerFirstName,
        lastName: _registerLastName,
      );
      
      if (success) {
        // Показываем уведомление об успешной регистрации и автоматическом входе
        diManager.snackBarService.showSuccess('Регистрация успешна! Вы автоматически вошли в систему.');
        
        // Очищаем поля регистрации после успешной регистрации
        clearRegisterFields();
      }
    } catch (e) {
      diManager.snackBarService.showError('Ошибка регистрации: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  // Сброс пароля (заглушка)
  void forgotPassword() {
    diManager.snackBarService.showInfo('Функция восстановления пароля в разработке');
  }

  // Очистка полей
  void clearLoginFields() {
    _loginEmail = '';
    _loginPassword = '';
    notifyListeners();
  }

  void clearRegisterFields() {
    _registerEmail = '';
    _registerPassword = '';
    _registerFirstName = '';
    _registerLastName = '';
    _confirmPassword = '';
    notifyListeners();
  }
}
