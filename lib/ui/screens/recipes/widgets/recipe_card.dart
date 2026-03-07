import 'package:flutter/material.dart';
import 'package:nutrition_app/domain/models/recipe/recipe_model.dart';
import 'package:nutrition_app/ui/screens/recipes/vm.dart';

class RecipeCard extends StatelessWidget {
  final RecipeWithIngredients recipe;
  final RecipesViewModel viewModel;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.viewModel,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок и меню
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      recipe.recipe.name,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _buildMenuButton(context),
                ],
              ),

              const SizedBox(height: 8),

              // Категория и статус
              Row(
                children: [
                  if (recipe.recipe.category != null && recipe.recipe.category!.isNotEmpty)
                    _buildCategoryChip(context),
                  const SizedBox(width: 8),
                  _buildStatusChip(context),
                ],
              ),

              const SizedBox(height: 12),

              // Питательная ценность
              _buildNutritionInfo(context),

              const SizedBox(height: 12),

              // Дата создания и количество ингредиентов
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    viewModel.formatDate(recipe.recipe.createdAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${recipe.ingredients.length} ${_getIngredientText(recipe.ingredients.length)}',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      itemBuilder: (context) => [
        const PopupMenuItem<String>(
          value: 'view',
          child: Row(
            children: [
              Icon(Icons.visibility, size: 20),
              SizedBox(width: 8),
              Text('Просмотреть'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, size: 20),
              SizedBox(width: 8),
              Text('Редактировать'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, size: 20, color: Colors.red),
              const SizedBox(width: 8),
              Text(
                'Удалить',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'view':
            onTap?.call();
            break;
          case 'edit':
            // TODO: Реализовать редактирование
            break;
          case 'delete':
            _showDeleteDialog(context);
            break;
        }
      },
    );
  }

  Widget _buildCategoryChip(BuildContext context) {
    return Chip(
      label: Text(
        recipe.recipe.category!,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    final isPublic = recipe.recipe.isPublic;
    return Chip(
      label: Text(
        isPublic ? 'Публичный' : 'Приватный',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isPublic
                  ? Theme.of(context).colorScheme.secondary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
      backgroundColor: isPublic
          ? Theme.of(context).colorScheme.secondary.withOpacity(0.1)
          : Theme.of(context).colorScheme.surfaceVariant,
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildNutritionInfo(BuildContext context) {
    final nutrition = viewModel.getRecipeNutrition(recipe);
    final formattedNutrition = viewModel.getFormattedNutrition(recipe);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Питательная ценность на порцию:',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            formattedNutrition,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          _buildNutritionBars(context, nutrition),
        ],
      ),
    );
  }

  Widget _buildNutritionBars(BuildContext context, Map<String, double> nutrition) {
    final total = nutrition['calories']!;
    if (total == 0) return const SizedBox();

    final proteinPercent = (nutrition['protein']! * 4 / total * 100).clamp(0, 100);
    final fatPercent = (nutrition['fat']! * 9 / total * 100).clamp(0, 100);
    final carbsPercent = (nutrition['carbs']! * 4 / total * 100).clamp(0, 100);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: proteinPercent.round(),
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Expanded(
              flex: fatPercent.round(),
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Expanded(
              flex: carbsPercent.round(),
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Б: ${nutrition['protein']!.round()}г',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.blue,
                  ),
            ),
            Text(
              'Ж: ${nutrition['fat']!.round()}г',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.orange,
                  ),
            ),
            Text(
              'У: ${nutrition['carbs']!.round()}г',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.green,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  String _getIngredientText(int count) {
    if (count % 10 == 1 && count % 100 != 11) return 'ингредиент';
    if (count % 10 >= 2 && count % 10 <= 4 && (count % 100 < 10 || count % 100 >= 20)) {
      return 'ингредиента';
    }
    return 'ингредиентов';
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить рецепт'),
        content: Text('Вы уверены, что хотите удалить рецепт "${recipe.recipe.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onDelete?.call();
            },
            child: const Text(
              'Удалить',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}