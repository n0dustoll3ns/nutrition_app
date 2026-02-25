import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nutrition_app/ui/screens/diary/vm.dart';
import 'package:nutrition_app/ui/screens/diary/widgets/date_selector.dart';
import 'package:nutrition_app/ui/screens/diary/widgets/nutrition_summary.dart';
import 'package:nutrition_app/ui/screens/diary/widgets/meal_section.dart';

class DiaryView extends StatefulWidget {
  const DiaryView({super.key});

  @override
  State<DiaryView> createState() => _DiaryViewState();
}

class _DiaryViewState extends State<DiaryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<DiaryViewModel>();
      viewModel.init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DiaryViewModel(diManager: context.read()),
      child: Consumer<DiaryViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Дневник питания'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    // TODO: Переход на экран добавления записи
                    _showAddEntryDialog(context, viewModel);
                  },
                  tooltip: 'Добавить запись',
                ),
                IconButton(
                  icon: const Icon(Icons.today),
                  onPressed: viewModel.goToToday,
                  tooltip: 'Сегодня',
                ),
              ],
            ),
            body: _buildBody(context, viewModel),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                // TODO: Переход на экран добавления записи
                _showAddEntryDialog(context, viewModel);
              },
              child: const Icon(Icons.add),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, DiaryViewModel viewModel) {
    if (viewModel.isLoading && viewModel.entries.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.error != null && viewModel.entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Ошибка: ${viewModel.error}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: viewModel.loadDiaryData,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadDiaryData,
      child: CustomScrollView(
        slivers: [
          // Заголовок с датой
          SliverToBoxAdapter(
            child: DateSelector(
              selectedDate: viewModel.selectedDate,
              formattedDate: viewModel.formattedDate,
              onPreviousDay: viewModel.previousDay,
              onNextDay: viewModel.nextDay,
              onDateSelected: viewModel.selectDate,
            ),
          ),

          // Сводка по питательным веществам
          SliverToBoxAdapter(
            child: NutritionSummary(
              summary: viewModel.summary,
              isLoading: viewModel.isLoading,
            ),
          ),

          // Разделы по приемам пищи
          ..._buildMealSections(context, viewModel),

          // Пустое состояние
          if (viewModel.entries.isEmpty && !viewModel.isLoading)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.restaurant,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Записей нет',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Добавьте первую запись о питании',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                          ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        _showAddEntryDialog(context, viewModel);
                      },
                      child: const Text('Добавить запись'),
                    ),
                  ],
                ),
              ),
            ),

          // Отступ внизу
          const SliverToBoxAdapter(
            child: SizedBox(height: 80),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMealSections(BuildContext context, DiaryViewModel viewModel) {
    final mealTypes = viewModel.entriesByMealType.keys.toList();
    final widgets = <Widget>[];

    for (final mealType in mealTypes) {
      final entries = viewModel.getEntriesForMealType(mealType);
      final calories = viewModel.getCaloriesForMealType(mealType);

      widgets.add(
        SliverToBoxAdapter(
          child: MealSection(
            mealType: mealType,
            entries: entries,
            totalCalories: calories,
            onAddEntry: () {
              _showAddEntryDialog(context, viewModel, mealType: mealType);
            },
            onDeleteEntry: viewModel.deleteEntry,
          ),
        ),
      );
    }

    return widgets;
  }

  void _showAddEntryDialog(BuildContext context, DiaryViewModel viewModel, {String? mealType}) {
    // TODO: Заменить на полноценный экран добавления записи
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить запись'),
        content: const Text('Экран добавления записи будет реализован позже.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}