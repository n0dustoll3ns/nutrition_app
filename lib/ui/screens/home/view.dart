import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nutrition_app/ui/screens/home/vm.dart';
import 'package:nutrition_app/ui/screens/diary/view.dart';
import 'package:nutrition_app/ui/screens/recipes/view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(diManager: context.read()),
      child: Consumer<HomeViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Nutrition App'),
              actions: [IconButton(icon: const Icon(Icons.logout), onPressed: viewModel.handleLogout, tooltip: 'Выйти')],
            ),
            body: _buildWidgetForIndex(viewModel.selectedIndex),
            bottomNavigationBar: BottomNavigationBar(
              items: HomeViewModel.navigationOptions.map((option) {
                return BottomNavigationBarItem(icon: Icon(option['icon'] as IconData), label: option['label'] as String);
              }).toList(),
              currentIndex: viewModel.selectedIndex,
              selectedItemColor: Theme.of(context).colorScheme.primary,
              unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
              onTap: viewModel.setSelectedIndex,
            ),
          );
        },
      ),
    );
  }

  Widget _buildWidgetForIndex(int index) {
    switch (index) {
      case 0: // Главная
        return PlaceholderWidget(title: 'Главная', icon: Icons.home);
      case 1: // Дневник питания
        return const DiaryView();
      case 2: // Рецепты
        return const RecipesView();
      case 3: // Профиль
        return PlaceholderWidget(title: 'Профиль', icon: Icons.person);
      default:
        return PlaceholderWidget(title: 'Неизвестный раздел', icon: Icons.error);
    }
  }
}

class PlaceholderWidget extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderWidget({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Text(
            'Этот раздел находится в разработке',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }
}
