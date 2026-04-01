import 'package:equatable/equatable.dart';

/// Модель продукта из FatSecret API
class FatSecretFood extends Equatable {
  final String foodId;
  final String foodName;
  final String foodType;
  final String brandName;
  final String foodUrl;
  final double? calories;
  final double? protein;
  final double? fat;
  final double? carbohydrates;
  final String? servingDescription;
  final double? servingSize;
  final String? servingUnit;

  const FatSecretFood({
    required this.foodId,
    required this.foodName,
    required this.foodType,
    required this.brandName,
    required this.foodUrl,
    this.calories,
    this.protein,
    this.fat,
    this.carbohydrates,
    this.servingDescription,
    this.servingSize,
    this.servingUnit,
  });

  factory FatSecretFood.fromJson(Map<String, dynamic> json) {
    return FatSecretFood(
      foodId: json['food_id']?.toString() ?? '',
      foodName: json['food_name']?.toString() ?? '',
      foodType: json['food_type']?.toString() ?? '',
      brandName: json['brand_name']?.toString() ?? '',
      foodUrl: json['food_url']?.toString() ?? '',
      calories: _parseDouble(json['calories']),
      protein: _parseDouble(json['protein']),
      fat: _parseDouble(json['fat']),
      carbohydrates: _parseDouble(json['carbohydrate']),
      servingDescription: json['serving_description']?.toString(),
      servingSize: _parseDouble(json['serving_size']),
      servingUnit: json['serving_unit']?.toString(),
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.tryParse(value);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'food_id': foodId,
      'food_name': foodName,
      'food_type': foodType,
      'brand_name': brandName,
      'food_url': foodUrl,
      'calories': calories,
      'protein': protein,
      'fat': fat,
      'carbohydrate': carbohydrates,
      'serving_description': servingDescription,
      'serving_size': servingSize,
      'serving_unit': servingUnit,
    };
  }

  @override
  List<Object?> get props => [
        foodId,
        foodName,
        foodType,
        brandName,
        foodUrl,
        calories,
        protein,
        fat,
        carbohydrates,
        servingDescription,
        servingSize,
        servingUnit,
      ];
}

/// Ответ на поиск продуктов
class FatSecretFoodSearchResponse extends Equatable {
  final List<FatSecretFood> foods;
  final int maxResults;
  final int pageNumber;
  final int totalResults;

  const FatSecretFoodSearchResponse({
    required this.foods,
    required this.maxResults,
    required this.pageNumber,
    required this.totalResults,
  });

  factory FatSecretFoodSearchResponse.fromJson(Map<String, dynamic> json) {
    final foodsJson = json['foods']?['food'] ?? [];
    List<FatSecretFood> foodsList = [];
    
    if (foodsJson is List) {
      foodsList = foodsJson.map((item) => FatSecretFood.fromJson(item)).toList();
    }

    return FatSecretFoodSearchResponse(
      foods: foodsList,
      maxResults: int.tryParse(json['max_results']?.toString() ?? '0') ?? 0,
      pageNumber: int.tryParse(json['page_number']?.toString() ?? '0') ?? 0,
      totalResults: int.tryParse(json['total_results']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'foods': {'food': foods.map((f) => f.toJson()).toList()},
      'max_results': maxResults,
      'page_number': pageNumber,
      'total_results': totalResults,
    };
  }

  @override
  List<Object?> get props => [foods, maxResults, pageNumber, totalResults];
}

/// Детальная информация о продукте
class FatSecretFoodDetails extends Equatable {
  final FatSecretFood food;
  final List<FatSecretServing> servings;

  const FatSecretFoodDetails({
    required this.food,
    required this.servings,
  });

  factory FatSecretFoodDetails.fromJson(Map<String, dynamic> json) {
    final food = FatSecretFood.fromJson(json);
    final servingsJson = json['servings']?['serving'] ?? [];
    List<FatSecretServing> servingsList = [];
    
    if (servingsJson is List) {
      servingsList = servingsJson.map((item) => FatSecretServing.fromJson(item)).toList();
    }

    return FatSecretFoodDetails(
      food: food,
      servings: servingsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      ...food.toJson(),
      'servings': {'serving': servings.map((s) => s.toJson()).toList()},
    };
  }

  @override
  List<Object?> get props => [food, servings];
}

/// Информация о порции
class FatSecretServing extends Equatable {
  final String servingId;
  final String servingDescription;
  final double servingSize;
  final String servingUnit;
  final String metricServingAmount;
  final String metricServingUnit;
  final double calories;
  final double protein;
  final double fat;
  final double carbohydrates;

  const FatSecretServing({
    required this.servingId,
    required this.servingDescription,
    required this.servingSize,
    required this.servingUnit,
    required this.metricServingAmount,
    required this.metricServingUnit,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbohydrates,
  });

  factory FatSecretServing.fromJson(Map<String, dynamic> json) {
    return FatSecretServing(
      servingId: json['serving_id']?.toString() ?? '',
      servingDescription: json['serving_description']?.toString() ?? '',
      servingSize: _parseDouble(json['serving_size']) ?? 0.0,
      servingUnit: json['serving_unit']?.toString() ?? '',
      metricServingAmount: json['metric_serving_amount']?.toString() ?? '',
      metricServingUnit: json['metric_serving_unit']?.toString() ?? '',
      calories: _parseDouble(json['calories']) ?? 0.0,
      protein: _parseDouble(json['protein']) ?? 0.0,
      fat: _parseDouble(json['fat']) ?? 0.0,
      carbohydrates: _parseDouble(json['carbohydrate']) ?? 0.0,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'serving_id': servingId,
      'serving_description': servingDescription,
      'serving_size': servingSize,
      'serving_unit': servingUnit,
      'metric_serving_amount': metricServingAmount,
      'metric_serving_unit': metricServingUnit,
      'calories': calories,
      'protein': protein,
      'fat': fat,
      'carbohydrate': carbohydrates,
    };
  }

  @override
  List<Object?> get props => [
        servingId,
        servingDescription,
        servingSize,
        servingUnit,
        metricServingAmount,
        metricServingUnit,
        calories,
        protein,
        fat,
        carbohydrates,
      ];
}