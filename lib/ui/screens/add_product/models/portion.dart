import 'package:equatable/equatable.dart';
import 'package:nutrition_app/domain/models/food/food_model.dart';

/// Модель порции продукта
class Portion extends Equatable {
  final double amount;
  final String unit;
  final String label;

  const Portion({
    required this.amount,
    required this.unit,
    required this.label,
  });

  /// Стандартная порция (100г)
  static const Portion standard = Portion(
    amount: 100,
    unit: 'g',
    label: '100 г',
  );

  /// Создает порцию на основе данных из API
  /// Если в API указана порция - используем ее, иначе стандартную 100г
  factory Portion.fromApiData(Map<String, dynamic>? apiData) {
    if (apiData != null &&
        apiData['serving_size'] != null &&
        apiData['serving_unit'] != null) {
      return Portion(
        amount: (apiData['serving_size'] as num).toDouble(),
        unit: apiData['serving_unit'] as String,
        label: '${apiData['serving_size']} ${apiData['serving_unit']}',
      );
    }
    return Portion.standard;
  }

  @override
  List<Object?> get props => [amount, unit, label];
}

/// Утилиты для расчета нутриентов
class NutritionCalculator {
  /// Рассчитывает нутриенты для заданного количества продукта
  static Map<String, double> calculateNutrientsForAmount(
    List<Nutrient> nutrients,
    double baseAmount, // Количество, для которого указаны нутриенты (обычно 100г)
    double targetAmount, // Целевое количество
  ) {
    final result = <String, double>{};
    final ratio = targetAmount / baseAmount;

    for (final nutrient in nutrients) {
      result[nutrient.nutrientName] = nutrient.amount * ratio;
    }

    return result;
  }

  /// Получает значение конкретного нутриента
  static double getNutrientValue(
    List<Nutrient> nutrients,
    String nutrientName,
  ) {
    return nutrients
        .firstWhere(
          (n) => n.nutrientName.toLowerCase().contains(nutrientName.toLowerCase()),
          orElse: () => Nutrient(id: 0, nutrientName: '', unitName: '', amount: 0),
        )
        .amount;
  }

  /// Получает КБЖУ из списка нутриентов
  static Map<String, double> getMacronutrients(List<Nutrient> nutrients) {
    return {
      'calories': getNutrientValue(nutrients, 'energy'),
      'protein': getNutrientValue(nutrients, 'protein'),
      'fat': getNutrientValue(nutrients, 'total lipid'),
      'carbs': getNutrientValue(nutrients, 'carbohydrate'),
    };
  }

  /// Форматирует нутриенты для отображения
  static String formatNutrient(double value, String unit) {
    if (value == 0) return '0 $unit';
    if (value < 1) return '${value.toStringAsFixed(1)} $unit';
    return '${value.toStringAsFixed(0)} $unit';
  }
}

/// Модель для отображения продукта в списке
class ProductDisplayItem {
  final FoodWithNutrients foodWithNutrients;
  final Portion standardPortion;
  final Map<String, double> standardPortionNutrients;
  final bool isRecipe;

  ProductDisplayItem({
    required this.foodWithNutrients,
    required this.standardPortion,
    required this.standardPortionNutrients,
    this.isRecipe = false,
  });

  factory ProductDisplayItem.fromFoodWithNutrients(FoodWithNutrients food) {
    // Определяем, является ли продукт рецептом
    final isRecipe = food.food.dataType.toLowerCase().contains('recipe') ||
        food.food.foodClass.toLowerCase().contains('recipe');

    // Получаем стандартную порцию
    // TODO: В будущем получать информацию о порциях из API
    final standardPortion = Portion.standard;

    // Рассчитываем нутриенты для стандартной порции
    final standardPortionNutrients = NutritionCalculator.calculateNutrientsForAmount(
      food.nutrients,
      100, // Базовое количество (100г)
      standardPortion.amount,
    );

    return ProductDisplayItem(
      foodWithNutrients: food,
      standardPortion: standardPortion,
      standardPortionNutrients: standardPortionNutrients,
      isRecipe: isRecipe,
    );
  }

  /// Название продукта
  String get name => foodWithNutrients.food.description;

  /// КБЖУ для стандартной порции
  Map<String, double> get macronutrients {
    final allNutrients = NutritionCalculator.getMacronutrients(foodWithNutrients.nutrients);
    final ratio = standardPortion.amount / 100;
    
    return {
      'calories': (allNutrients['calories'] ?? 0) * ratio,
      'protein': (allNutrients['protein'] ?? 0) * ratio,
      'fat': (allNutrients['fat'] ?? 0) * ratio,
      'carbs': (allNutrients['carbs'] ?? 0) * ratio,
    };
  }
}