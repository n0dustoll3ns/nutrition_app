import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nutrition_app/di/di_manager.dart';
import 'package:nutrition_app/ui/screens/add_product/vm.dart';
import 'package:nutrition_app/ui/screens/add_product/widgets/compact_summary.dart';
import 'package:nutrition_app/ui/screens/add_product/widgets/meal_type_selector.dart';
import 'package:nutrition_app/ui/screens/add_product/widgets/product_list_item.dart';
import 'package:nutrition_app/ui/screens/add_product/widgets/search_field.dart';

class AddProductView extends StatefulWidget {
  final DateTime selectedDate;

  const AddProductView({
    super.key,
    required this.selectedDate,
  });

  @override
  State<AddProductView> createState() => _AddProductViewState();
}

class _AddProductViewState extends State<AddProductView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<AddProductViewModel>();
      viewModel.init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AddProductViewModel(
        diManager: context.read<DIManager>(),
        selectedDate: widget.selectedDate,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Добавить продукт'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Consumer<AddProductViewModel>(
          builder: (context, viewModel, child) {
            return _buildBody(context, viewModel);
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AddProductViewModel viewModel) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;
    
    if (isWideScreen) {
      return _buildWideLayout(context, viewModel);
    } else {
      return _buildMobileLayout(context, viewModel);
    }
  }

  Widget _buildMobileLayout(BuildContext context, AddProductViewModel viewModel) {
    return Column(
      children: [
        // Компактная сводка дня
        CompactDaySummary(
          summary: viewModel.daySummary,
          isLoading: viewModel.isLoadingSummary,
        ),

        // Выбор приема пищи
        MealTypeSelector(
          selectedMealType: viewModel.selectedMealType,
          availableMealTypes: viewModel.availableMealTypes,
          onMealTypeSelected: viewModel.selectMealType,
          getDisplayName: viewModel.getMealTypeDisplayName,
        ),

        // Поле поиска
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SearchField(
            searchQuery: viewModel.searchQuery,
            onSearchChanged: viewModel.updateSearchQuery,
            onClearSearch: viewModel.clearSearch,
            isSearching: viewModel.isSearching,
          ),
        ),

        // Результаты поиска или сообщения
        Expanded(
          child: _buildSearchResults(context, viewModel),
        ),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context, AddProductViewModel viewModel) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Левая панель: сводка и выбор приема пищи
        Container(
          width: 300,
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Column(
            children: [
              // Компактная сводка дня
              CompactDaySummary(
                summary: viewModel.daySummary,
                isLoading: viewModel.isLoadingSummary,
              ),

              // Выбор приема пищи
              MealTypeSelector(
                selectedMealType: viewModel.selectedMealType,
                availableMealTypes: viewModel.availableMealTypes,
                onMealTypeSelected: viewModel.selectMealType,
                getDisplayName: viewModel.getMealTypeDisplayName,
              ),
            ],
          ),
        ),

        // Правая панель: поиск и результаты
        Expanded(
          child: Column(
            children: [
              // Поле поиска
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: SearchField(
                  searchQuery: viewModel.searchQuery,
                  onSearchChanged: viewModel.updateSearchQuery,
                  onClearSearch: viewModel.clearSearch,
                  isSearching: viewModel.isSearching,
                ),
              ),

              // Результаты поиска
              Expanded(
                child: _buildSearchResults(context, viewModel),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(BuildContext context, AddProductViewModel viewModel) {
    if (viewModel.searchQuery.isEmpty) {
      return _buildEmptyState(context, 'Введите название продукта для поиска');
    }

    if (viewModel.isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.searchError != null) {
      return _buildErrorState(context, viewModel.searchError!);
    }

    if (viewModel.searchResults.isEmpty) {
      return _buildEmptyState(context, 'Ничего не найдено');
    }

    return _buildResultsList(context, viewModel);
  }

  Widget _buildResultsList(BuildContext context, AddProductViewModel viewModel) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: viewModel.searchResults.length,
      itemBuilder: (context, index) {
        final product = viewModel.searchResults[index];
        return ProductListItem(
          product: product,
          isAdding: viewModel.addingProductId == product.foodWithNutrients.food.fdcId.toString(),
          onQuickAdd: () => viewModel.addProductQuick(product),
          onAddWithAmount: (amount, unit) => viewModel.addProductWithAmount(product, amount, unit),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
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
            error,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final viewModel = context.read<AddProductViewModel>();
              viewModel.updateSearchQuery(viewModel.searchQuery);
            },
            child: const Text('Повторить'),
          ),
        ],
      ),
    );
  }
}