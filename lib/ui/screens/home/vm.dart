import 'package:flutter/material.dart';
import 'package:nutrition_app/di/di_manager.dart';

class HomeViewModel with ChangeNotifier {
  final DIManager diManager;

  HomeViewModel({required this.diManager});

  // Состояние выбранного индекса навигации
  int _selectedIndex = 1;
  int get selectedIndex => _selectedIndex;

  void setSelectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  // Бизнес-логика выхода из системы
  Future<void> handleLogout() async {
    try {
      await diManager.authUseCase.logout();
      // Успешный выход - переход произойдет автоматически через authState
    } catch (e) {
      diManager.snackBarService.showError('Ошибка при выходе: ${e.toString()}');
    }
  }

  // Список опций для навигации (можно вынести в константы или конфигурацию)
  static const List<Map<String, dynamic>> navigationOptions = [
    {'label': 'Главная', 'icon': Icons.home},
    {'label': 'Дневник питания', 'icon': Icons.restaurant},
    {'label': 'Рецепты', 'icon': Icons.soup_kitchen_outlined},
    {'label': 'Профиль', 'icon': Icons.person},
  ];
}
