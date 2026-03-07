import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/ui/screens/recipes/vm.dart';
import 'package:nutrition_app/ui/screens/recipes/widgets/recipe_card.dart';

class RecipesView extends StatelessWidget {
  const RecipesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RecipesViewModel(diManager: context.read<DIManager>()),
      child: Consumer<RecipesViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            body: _buildBody(context, viewModel),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, RecipesViewModel viewModel) {
    if (viewModel.isLoading && viewModel.recipes.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.error != null && viewModel.recipes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                viewModel.error!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: viewModel.loadRecipes,
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.refreshRecipes,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('Мои рецепты'),
            floating: true,
            snap: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  // TODO: Реализовать поиск рецептов
                },
                tooltip: 'Поиск рецептов',
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  // TODO: Реализовать создание рецепта
                },
                tooltip: 'Создать рецепт',
              ),
            ],
          ),
          if (viewModel.recipes.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.soup_kitchen_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'У вас пока нет рецептов',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Создайте свой первый рецепт!',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                          ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Реализовать создание рецепта
                      },
                      child: const Text('Создать рецепт'),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == viewModel.recipes.length) {
                    if (viewModel.isLoadingMore) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    if (viewModel.hasMore) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        viewModel.onScrollEnd();
                      });
                    }
                    return const SizedBox.shrink();
                  }

                  final recipe = viewModel.recipes[index];
                  return RecipeCard(
                    recipe: recipe,
                    viewModel: viewModel,
                    onTap: () {
                      // TODO: Реализовать просмотр деталей рецепта
                    },
                    onDelete: () {
                      viewModel.deleteRecipe(recipe.recipe.id);
                    },
                  );
                },
                childCount: viewModel.recipes.length + (viewModel.hasMore ? 1 : 0),
              ),
            ),
        ],
      ),
    );
  }
}