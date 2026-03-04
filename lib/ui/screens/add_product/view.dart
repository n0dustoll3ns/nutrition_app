import 'package:flutter/material.dart';
import 'package:nutrition_app/ui/screens/add_product/models/portion.dart';
import 'package:provider/provider.dart';
import 'package:nutrition_app/ui/screens/add_product/vm.dart';
import 'package:nutrition_app/ui/screens/add_product/widgets/compact_summary.dart';
import 'package:nutrition_app/ui/screens/add_product/widgets/meal_type_selector.dart';
import 'package:nutrition_app/ui/screens/add_product/widgets/search_field.dart';

part 'widgets/item.dart';

class AddProductView extends StatelessWidget {
  final DateTime selectedDate;

  const AddProductView({super.key, required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;
    return ChangeNotifierProvider(
      create: (context) => AddProductViewModel(diManager: context.read(), selectedDate: selectedDate),
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Добавить продукт'),
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        ),
        body: isWideScreen ? _buildWideLayout(context) : _buildMobileLayout(context),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    final vm = context.read<AddProductViewModel>();

    final daySummary = context.select((AddProductViewModel vm) => vm.daySummary);
    final isLoadingSummary = context.select((AddProductViewModel vm) => vm.isLoadingSummary);
    final searchQuery = context.select((AddProductViewModel vm) => vm.searchQuery);
    final isSearching = context.select((AddProductViewModel vm) => vm.isSearching);
    final selectedMealType = context.select((AddProductViewModel vm) => vm.selectedMealType);
    final availableMealTypes = context.select((AddProductViewModel vm) => vm.availableMealTypes);

    return Column(
      children: [
        // Компактная сводка дня
        CompactDaySummary(summary: daySummary, isLoading: isLoadingSummary),

        // Выбор приема пищи
        MealTypeSelector(
          selectedMealType: selectedMealType,
          availableMealTypes: availableMealTypes,
          onMealTypeSelected: vm.selectMealType,
          getDisplayName: vm.getMealTypeDisplayName,
        ),

        // Поле поиска
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SearchField(
            searchQuery: searchQuery,
            onSearchChanged: vm.updateSearchQuery,
            onClearSearch: vm.clearSearch,
            isSearching: isSearching,
          ),
        ),

        // Результаты поиска или сообщения
        Expanded(child: _buildSearchResults(context)),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    final vm = context.read<AddProductViewModel>();
    final daySummary = context.select((AddProductViewModel vm) {
      print("getting daySummary on select");
      var daySummary = vm.daySummary;
      print('daySummary = ${daySummary}');
      print("getting daySummary on selectEnd");
      return daySummary;
    });
    final isLoadingSummary = context.select((AddProductViewModel vm) => vm.isLoadingSummary);
    final searchQuery = context.select((AddProductViewModel vm) => vm.searchQuery);
    final isSearching = context.select((AddProductViewModel vm) => vm.isSearching);
    final selectedMealType = context.select((AddProductViewModel vm) => vm.selectedMealType);
    final availableMealTypes = context.select((AddProductViewModel vm) => vm.availableMealTypes);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Левая панель: сводка и выбор приема пищи
        Container(
          width: 300,
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: Theme.of(context).dividerColor, width: 1)),
          ),
          child: Column(
            children: [
              // Компактная сводка дня
              CompactDaySummary(summary: daySummary, isLoading: isLoadingSummary),

              // Выбор приема пищи
              MealTypeSelector(
                selectedMealType: selectedMealType,
                availableMealTypes: availableMealTypes,
                onMealTypeSelected: vm.selectMealType,
                getDisplayName: vm.getMealTypeDisplayName,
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
                  searchQuery: searchQuery,
                  onSearchChanged: vm.updateSearchQuery,
                  onClearSearch: vm.clearSearch,
                  isSearching: isSearching,
                ),
              ),

              // Результаты поиска
              Expanded(child: _buildSearchResults(context)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    final searchQuery = context.select((AddProductViewModel vm) => vm.searchQuery);
    final isSearching = context.select((AddProductViewModel vm) => vm.isSearching);
    final searchError = context.select((AddProductViewModel vm) => vm.searchError);
    final searchResults = context.select((AddProductViewModel vm) => vm.searchResults);

    if (searchQuery.isEmpty) {
      return _buildEmptyState(context, 'Введите название продукта для поиска');
    }

    if (isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (searchError != null) {
      return _buildErrorState(context, searchError);
    }

    if (searchResults.isEmpty) {
      return _buildEmptyState(context, 'Ничего не найдено');
    }

    return _buildResultsList(context, searchResults);
  }

  Widget _buildResultsList(BuildContext context, List<ProductDisplayItem> searchResults) {
    final vm = context.read<AddProductViewModel>();
    final addingProductId = context.select((AddProductViewModel vm) => vm.addingProductId);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final product = searchResults[index];
        return _Item(
          product: product,
          isAdding: addingProductId == product.foodWithNutrients.food.fdcId.toString(),
          onQuickAdd: () => vm.addProductQuick(product),
          onAddWithAmount: (amount, unit) => vm.addProductWithAmount(product, amount, unit),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    final searchQuery = context.select((AddProductViewModel vm) => vm.searchQuery);
    final vm = context.read<AddProductViewModel>();

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Theme.of(context).colorScheme.error),
          const SizedBox(height: 16),
          Text(
            error,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () => vm.updateSearchQuery(searchQuery), child: const Text('Повторить')),
        ],
      ),
    );
  }
}
