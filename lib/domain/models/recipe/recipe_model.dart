import 'package:equatable/equatable.dart';
import '../food/food_model.dart';

class Recipe extends Equatable {
  final int id;
  final String userId;
  final String name;
  final String? description;
  final String? category;
  final bool isPublic;
  final double totalWeight;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Recipe({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.category,
    required this.isPublic,
    required this.totalWeight,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      category: json['category'],
      isPublic: json['isPublic'] ?? false,
      totalWeight: (json['totalWeight'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'category': category,
      'isPublic': isPublic,
      'totalWeight': totalWeight,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    description,
    category,
    isPublic,
    totalWeight,
    createdAt,
    updatedAt,
  ];
}

class RecipeIngredient extends Equatable {
  final String id;
  final int recipeId;
  final int? fdcId;
  final String? customFoodName;
  final double amountGrams;
  final double? caloriesPer100g;
  final double? proteinPer100g;
  final double? fatPer100g;
  final double? carbsPer100g;

  const RecipeIngredient({
    required this.id,
    required this.recipeId,
    this.fdcId,
    this.customFoodName,
    required this.amountGrams,
    this.caloriesPer100g,
    this.proteinPer100g,
    this.fatPer100g,
    this.carbsPer100g,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      id: json['id'] ?? '',
      recipeId: json['recipeId'] ?? 0,
      fdcId: json['fdcId'],
      customFoodName: json['customFoodName'],
      amountGrams: (json['amountGrams'] ?? 0).toDouble(),
      caloriesPer100g: (json['caloriesPer100g'] ?? 0).toDouble(),
      proteinPer100g: (json['proteinPer100g'] ?? 0).toDouble(),
      fatPer100g: (json['fatPer100g'] ?? 0).toDouble(),
      carbsPer100g: (json['carbsPer100g'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipeId': recipeId,
      'fdcId': fdcId,
      'customFoodName': customFoodName,
      'amountGrams': amountGrams,
      'caloriesPer100g': caloriesPer100g,
      'proteinPer100g': proteinPer100g,
      'fatPer100g': fatPer100g,
      'carbsPer100g': carbsPer100g,
    };
  }

  @override
  List<Object?> get props => [
    id,
    recipeId,
    fdcId,
    customFoodName,
    amountGrams,
    caloriesPer100g,
    proteinPer100g,
    fatPer100g,
    carbsPer100g,
  ];
}

class RecipeWithIngredients extends Equatable {
  final Recipe recipe;
  final List<RecipeIngredient> ingredients;

  const RecipeWithIngredients({
    required this.recipe,
    required this.ingredients,
  });

  factory RecipeWithIngredients.fromJson(Map<String, dynamic> json) {
    return RecipeWithIngredients(
      recipe: Recipe.fromJson(json['recipe'] ?? {}),
      ingredients: (json['ingredients'] as List<dynamic>?)
          ?.map((e) => RecipeIngredient.fromJson(e))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recipe': recipe.toJson(),
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [recipe, ingredients];
}

class RecipeCreate extends Equatable {
  final String name;
  final String? description;
  final String? category;
  final bool isPublic;
  final List<RecipeIngredientCreate> ingredients;

  const RecipeCreate({
    required this.name,
    this.description,
    this.category,
    required this.isPublic,
    required this.ingredients,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'isPublic': isPublic,
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [name, description, category, isPublic, ingredients];
}

class RecipeIngredientCreate extends Equatable {
  final int? fdcId;
  final String? customFoodName;
  final double amountGrams;

  const RecipeIngredientCreate({
    this.fdcId,
    this.customFoodName,
    required this.amountGrams,
  });

  Map<String, dynamic> toJson() {
    return {
      'fdcId': fdcId,
      'customFoodName': customFoodName,
      'amountGrams': amountGrams,
    };
  }

  @override
  List<Object?> get props => [fdcId, customFoodName, amountGrams];
}

class RecipeUpdate extends Equatable {
  final String? name;
  final String? description;
  final String? category;
  final bool? isPublic;

  const RecipeUpdate({
    this.name,
    this.description,
    this.category,
    this.isPublic,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (name != null) json['name'] = name;
    if (description != null) json['description'] = description;
    if (category != null) json['category'] = category;
    if (isPublic != null) json['isPublic'] = isPublic;
    return json;
  }

  @override
  List<Object?> get props => [name, description, category, isPublic];
}

class RecipeSearchRequest extends Equatable {
  final String query;
  final int limit;
  final int offset;
  final bool publicOnly;

  const RecipeSearchRequest({
    required this.query,
    this.limit = 20,
    this.offset = 0,
    this.publicOnly = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'query': query,
      'limit': limit,
      'offset': offset,
      'publicOnly': publicOnly,
    };
  }

  @override
  List<Object?> get props => [query, limit, offset, publicOnly];
}

class RecipeSearchResponse extends Equatable {
  final List<RecipeWithIngredients> data;
  final Pagination pagination;

  const RecipeSearchResponse({
    required this.data,
    required this.pagination,
  });

  factory RecipeSearchResponse.fromJson(Map<String, dynamic> json) {
    return RecipeSearchResponse(
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => RecipeWithIngredients.fromJson(e))
          .toList() ?? [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [data, pagination];
}

class CombinedSearchResult extends Equatable {
  final String type; // 'food' или 'recipe'
  final FoodWithNutrients? food;
  final RecipeWithIngredients? recipe;

  const CombinedSearchResult({
    required this.type,
    this.food,
    this.recipe,
  });

  factory CombinedSearchResult.fromJson(Map<String, dynamic> json) {
    return CombinedSearchResult(
      type: json['type'] ?? '',
      food: json['food'] != null ? FoodWithNutrients.fromJson(json['food']) : null,
      recipe: json['recipe'] != null ? RecipeWithIngredients.fromJson(json['recipe']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{'type': type};
    if (food != null) json['food'] = food!.toJson();
    if (recipe != null) json['recipe'] = recipe!.toJson();
    return json;
  }

  @override
  List<Object?> get props => [type, food, recipe];
}

class CombinedSearchResponse extends Equatable {
  final List<CombinedSearchResult> data;
  final Pagination pagination;

  const CombinedSearchResponse({
    required this.data,
    required this.pagination,
  });

  factory CombinedSearchResponse.fromJson(Map<String, dynamic> json) {
    return CombinedSearchResponse(
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => CombinedSearchResult.fromJson(e))
          .toList() ?? [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [data, pagination];
}
