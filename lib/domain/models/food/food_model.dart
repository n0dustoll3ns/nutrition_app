import 'package:equatable/equatable.dart';

class Food extends Equatable {
  final int fdcId;
  final String description;
  final String dataType;
  final String foodClass;
  final String publicationDate;

  const Food({
    required this.fdcId,
    required this.description,
    required this.dataType,
    required this.foodClass,
    required this.publicationDate,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      fdcId: json['fdc_id'] ?? 0,
      description: json['description'] ?? '',
      dataType: json['data_type'] ?? '',
      foodClass: json['food_class'] ?? '',
      publicationDate: json['publication_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fdc_id': fdcId,
      'description': description,
      'data_type': dataType,
      'food_class': foodClass,
      'publication_date': publicationDate,
    };
  }

  @override
  List<Object?> get props => [
    fdcId,
    description,
    dataType,
    foodClass,
    publicationDate,
  ];
}

class Nutrient extends Equatable {
  final int id;
  final String nutrientName;
  final String unitName;
  final double amount;

  const Nutrient({
    required this.id,
    required this.nutrientName,
    required this.unitName,
    required this.amount,
  });

  factory Nutrient.fromJson(Map<String, dynamic> json) {
    return Nutrient(
      id: json['id'] ?? 0,
      nutrientName: json['nutrient_name'] ?? '',
      unitName: json['unit_name'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nutrient_name': nutrientName,
      'unit_name': unitName,
      'amount': amount,
    };
  }

  @override
  List<Object?> get props => [id, nutrientName, unitName, amount];
}

class FoodWithNutrients extends Equatable {
  final Food food;
  final List<Nutrient> nutrients;

  const FoodWithNutrients({required this.food, required this.nutrients});

  factory FoodWithNutrients.fromJson(Map<String, dynamic> json) {
    return FoodWithNutrients(
      food: Food.fromJson(json['food'] ?? {}),
      nutrients:
          (json['nutrients'] as List<dynamic>?)
              ?.map((e) => Nutrient.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'food': food.toJson(),
      'nutrients': nutrients.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [food, nutrients];
}

class FoodSearchResponse extends Equatable {
  final List<FoodWithNutrients> data;
  final Pagination pagination;

  const FoodSearchResponse({required this.data, required this.pagination});

  factory FoodSearchResponse.fromJson(Map<String, dynamic> json) {
    return FoodSearchResponse(
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => FoodWithNutrients.fromJson(e))
              .toList() ??
          [],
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

class Pagination extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const Pagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 0,
      total: json['total'] ?? 0,
      totalPages: json['total_pages'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'total_pages': totalPages,
    };
  }

  @override
  List<Object?> get props => [page, limit, total, totalPages];
}
