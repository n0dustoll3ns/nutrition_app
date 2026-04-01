import 'package:nutrition_app/domain/models/fatsecret/fatsecret_food.dart';
import 'package:nutrition_app/domain/models/food/food_model.dart';
import 'package:nutrition_app/ui/screens/add_product/models/portion.dart';

/// Адаптер для преобразования данных FatSecret в модели приложения
class FatSecretAdapter {
  /// Преобразует FatSecretFood в FoodWithNutrients
  static FoodWithNutrients toFoodWithNutrients(FatSecretFood fatSecretFood) {
    // Создаем базовую модель Food
    final food = Food(
      fdcId: int.tryParse(fatSecretFood.foodId) ?? 0,
      description: fatSecretFood.foodName,
      dataType: fatSecretFood.foodType,
      foodClass: fatSecretFood.brandName.isNotEmpty ? 'Branded' : 'Generic',
      publicationDate: '',
    );

    // Создаем список нутриентов из данных FatSecret
    final nutrients = <Nutrient>[];

    // Добавляем калории, если они есть
    if (fatSecretFood.calories != null) {
      nutrients.add(Nutrient(
        id: 1008, // Код для калорий
        nutrientName: 'Energy',
        unitName: 'kcal',
        amount: fatSecretFood.calories!,
      ));
    }

    // Добавляем белки, если они есть
    if (fatSecretFood.protein != null) {
      nutrients.add(Nutrient(
        id: 1003, // Код для белков
        nutrientName: 'Protein',
        unitName: 'g',
        amount: fatSecretFood.protein!,
      ));
    }

    // Добавляем жиры, если они есть
    if (fatSecretFood.fat != null) {
      nutrients.add(Nutrient(
        id: 1004, // Код для жиров
        nutrientName: 'Total lipid (fat)',
        unitName: 'g',
        amount: fatSecretFood.fat!,
      ));
    }

    // Добавляем углеводы, если они есть
    if (fatSecretFood.carbohydrates != null) {
      nutrients.add(Nutrient(
        id: 1005, // Код для углеводов
        nutrientName: 'Carbohydrate, by difference',
        unitName: 'g',
        amount: fatSecretFood.carbohydrates!,
      ));
    }

    return FoodWithNutrients(
      food: food,
      nutrients: nutrients,
    );
  }

  /// Преобразует FatSecretFoodDetails в FoodWithNutrients с учетом порции
  static FoodWithNutrients toFoodWithNutrientsFromDetails(
    FatSecretFoodDetails details,
    FatSecretServing? selectedServing,
  ) {
    final fatSecretFood = details.food;
    
    // Создаем базовую модель Food
    final food = Food(
      fdcId: int.tryParse(fatSecretFood.foodId) ?? 0,
      description: fatSecretFood.foodName,
      dataType: fatSecretFood.foodType,
      foodClass: fatSecretFood.brandName.isNotEmpty ? 'Branded' : 'Generic',
      publicationDate: '',
    );

    // Используем выбранную порцию или первую доступную
    final serving = selectedServing ?? (details.servings.isNotEmpty ? details.servings.first : null);
    
    // Создаем список нутриентов
    final nutrients = <Nutrient>[];

    if (serving != null) {
      // Добавляем нутриенты из выбранной порции
      nutrients.addAll([
        Nutrient(
          id: 1008,
          nutrientName: 'Energy',
          unitName: 'kcal',
          amount: serving.calories,
        ),
        Nutrient(
          id: 1003,
          nutrientName: 'Protein',
          unitName: 'g',
          amount: serving.protein,
        ),
        Nutrient(
          id: 1004,
          nutrientName: 'Total lipid (fat)',
          unitName: 'g',
          amount: serving.fat,
        ),
        Nutrient(
          id: 1005,
          nutrientName: 'Carbohydrate, by difference',
          unitName: 'g',
          amount: serving.carbohydrates,
        ),
      ]);
    } else {
      // Используем базовые данные из food, если нет информации о порции
      if (fatSecretFood.calories != null) {
        nutrients.add(Nutrient(
          id: 1008,
          nutrientName: 'Energy',
          unitName: 'kcal',
          amount: fatSecretFood.calories!,
        ));
      }
      if (fatSecretFood.protein != null) {
        nutrients.add(Nutrient(
          id: 1003,
          nutrientName: 'Protein',
          unitName: 'g',
          amount: fatSecretFood.protein!,
        ));
      }
      if (fatSecretFood.fat != null) {
        nutrients.add(Nutrient(
          id: 1004,
          nutrientName: 'Total lipid (fat)',
          unitName: 'g',
          amount: fatSecretFood.fat!,
        ));
      }
      if (fatSecretFood.carbohydrates != null) {
        nutrients.add(Nutrient(
          id: 1005,
          nutrientName: 'Carbohydrate, by difference',
          unitName: 'g',
          amount: fatSecretFood.carbohydrates!,
        ));
      }
    }

    return FoodWithNutrients(
      food: food,
      nutrients: nutrients,
    );
  }

  /// Создает Portion из FatSecretServing
  static Portion toPortion(FatSecretServing serving) {
    return Portion(
      amount: serving.servingSize,
      unit: serving.servingUnit,
      label: '${serving.servingDescription} (${serving.servingSize} ${serving.servingUnit})',
    );
  }

  /// Создает список доступных порций из FatSecretFoodDetails
  static List<Portion> toPortions(FatSecretFoodDetails details) {
    return details.servings.map((serving) => toPortion(serving)).toList();
  }

  /// Создает ProductDisplayItem из FatSecretFood
  static ProductDisplayItem toProductDisplayItem(FatSecretFood fatSecretFood) {
    final foodWithNutrients = toFoodWithNutrients(fatSecretFood);
    
    // Определяем стандартную порцию
    Portion standardPortion;
    if (fatSecretFood.servingSize != null && fatSecretFood.servingUnit != null) {
      standardPortion = Portion(
        amount: fatSecretFood.servingSize!,
        unit: fatSecretFood.servingUnit!,
        label: fatSecretFood.servingDescription ?? '${fatSecretFood.servingSize} ${fatSecretFood.servingUnit}',
      );
    } else {
      standardPortion = Portion.standard;
    }

    // Рассчитываем нутриенты для стандартной порции
    final standardPortionNutrients = NutritionCalculator.calculateNutrientsForAmount(
      foodWithNutrients.nutrients,
      100, // Базовое количество (100г)
      standardPortion.amount,
    );

    return ProductDisplayItem(
      foodWithNutrients: foodWithNutrients,
      standardPortion: standardPortion,
      standardPortionNutrients: standardPortionNutrients,
      isRecipe: false, // FatSecret не предоставляет информацию о рецептах
    );
  }

  /// Создает ProductDisplayItem из FatSecretFoodDetails
  static ProductDisplayItem toProductDisplayItemFromDetails(
    FatSecretFoodDetails details,
    FatSecretServing? selectedServing,
  ) {
    final foodWithNutrients = toFoodWithNutrientsFromDetails(details, selectedServing);
    
    // Определяем стандартную порцию
    Portion standardPortion;
    if (selectedServing != null) {
      standardPortion = toPortion(selectedServing);
    } else if (details.servings.isNotEmpty) {
      standardPortion = toPortion(details.servings.first);
    } else {
      standardPortion = Portion.standard;
    }

    // Рассчитываем нутриенты для стандартной порции
    final standardPortionNutrients = NutritionCalculator.calculateNutrientsForAmount(
      foodWithNutrients.nutrients,
      100, // Базовое количество (100г)
      standardPortion.amount,
    );

    return ProductDisplayItem(
      foodWithNutrients: foodWithNutrients,
      standardPortion: standardPortion,
      standardPortionNutrients: standardPortionNutrients,
      isRecipe: false,
    );
  }
}