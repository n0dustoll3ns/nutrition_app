import 'package:equatable/equatable.dart';

class DiaryEntry extends Equatable {
  final String id;
  final String userId;
  final int? fdcId;
  final String? foodName;
  final String? customFoodName;
  final int? recipeId; // НОВОЕ ПОЛЕ
  final double quantity;
  final String unit;
  final double amountGrams;
  final String mealType;
  final String date;
  final String? notes;
  final double? calculatedCalories;
  final double? calculatedProtein;
  final double? calculatedFat;
  final double? calculatedCarbs;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DiaryEntry({
    required this.id,
    required this.userId,
    this.fdcId,
    this.foodName,
    this.customFoodName,
    this.recipeId,
    required this.quantity,
    required this.unit,
    required this.amountGrams,
    required this.mealType,
    required this.date,
    this.notes,
    this.calculatedCalories,
    this.calculatedProtein,
    this.calculatedFat,
    this.calculatedCarbs,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      fdcId: json['fdc_id'],
      foodName: json['food_name'],
      customFoodName: json['custom_food_name'],
      recipeId: json['recipe_id'],
      quantity: (json['quantity'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
      amountGrams: (json['amount_grams'] ?? 0).toDouble(),
      mealType: json['meal_type'] ?? '',
      date: json['date'] ?? '',
      notes: json['notes'],
      calculatedCalories: (json['calculated_calories'] ?? 0).toDouble(),
      calculatedProtein: (json['calculated_protein'] ?? 0).toDouble(),
      calculatedFat: (json['calculated_fat'] ?? 0).toDouble(),
      calculatedCarbs: (json['calculated_carbs'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'fdc_id': fdcId,
      'food_name': foodName,
      'custom_food_name': customFoodName,
      'recipe_id': recipeId,
      'quantity': quantity,
      'unit': unit,
      'amount_grams': amountGrams,
      'meal_type': mealType,
      'date': date,
      'notes': notes,
      'calculated_calories': calculatedCalories,
      'calculated_protein': calculatedProtein,
      'calculated_fat': calculatedFat,
      'calculated_carbs': calculatedCarbs,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id, userId, fdcId, foodName, customFoodName, recipeId, quantity, unit,
    amountGrams, mealType, date, notes, calculatedCalories, calculatedProtein,
    calculatedFat, calculatedCarbs, createdAt, updatedAt
  ];
}

class CreateDiaryEntryRequest extends Equatable {
  final int? fdcId;
  final String? customFoodName;
  final int? recipeId; // НОВОЕ ПОЛЕ
  final double quantity;
  final String unit;
  final double amountGrams;
  final String mealType;
  final String date;
  final String? notes;
  final double? customCalories;
  final double? customProtein;
  final double? customFat;
  final double? customCarbs;

  const CreateDiaryEntryRequest({
    this.fdcId,
    this.customFoodName,
    this.recipeId,
    required this.quantity,
    required this.unit,
    required this.amountGrams,
    required this.mealType,
    required this.date,
    this.notes,
    this.customCalories,
    this.customProtein,
    this.customFat,
    this.customCarbs,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'quantity': quantity,
      'unit': unit,
      'amount_grams': amountGrams,
      'meal_type': mealType,
      'date': date,
    };

    if (fdcId != null) {
      json['fdc_id'] = fdcId;
    }
    if (customFoodName != null) {
      json['custom_food_name'] = customFoodName;
    }
    if (recipeId != null) {
      json['recipe_id'] = recipeId;
    }
    if (notes != null) {
      json['notes'] = notes;
    }
    if (customCalories != null) {
      json['custom_calories'] = customCalories;
    }
    if (customProtein != null) {
      json['custom_protein'] = customProtein;
    }
    if (customFat != null) {
      json['custom_fat'] = customFat;
    }
    if (customCarbs != null) {
      json['custom_carbs'] = customCarbs;
    }

    return json;
  }

  @override
  List<Object?> get props => [
    fdcId, customFoodName, recipeId, quantity, unit, amountGrams,
    mealType, date, notes, customCalories, customProtein, customFat, customCarbs
  ];
}

class UpdateDiaryEntryRequest extends CreateDiaryEntryRequest {
  const UpdateDiaryEntryRequest({
    super.fdcId,
    super.customFoodName,
    super.recipeId,
    required super.quantity,
    required super.unit,
    required super.amountGrams,
    required super.mealType,
    required super.date,
    super.notes,
    super.customCalories,
    super.customProtein,
    super.customFat,
    super.customCarbs,
  });
}

// Модель для дня с записями дневника (новая структура)
class DayData extends Equatable {
  final String date;
  final Map<String, List<DiaryEntry>> meals;
  final DiarySummary summary;

  const DayData({required this.date, required this.meals, required this.summary});

  factory DayData.fromJson(Map<String, dynamic> json) {
    final mealsJson = json['meals'] as Map<String, dynamic>? ?? {};
    final meals = <String, List<DiaryEntry>>{};

    for (final entry in mealsJson.entries) {
      final mealType = entry.key;
      final entriesList = entry.value as List<dynamic>? ?? [];
      meals[mealType] = entriesList.map((e) => DiaryEntry.fromJson(e)).toList();
    }

    return DayData(date: json['date'] ?? '', meals: meals, summary: DiarySummary.fromJson(json['summary'] ?? {}));
  }

  Map<String, dynamic> toJson() {
    final mealsJson = <String, dynamic>{};
    for (final entry in meals.entries) {
      mealsJson[entry.key] = entry.value.map((e) => e.toJson()).toList();
    }

    return {'date': date, 'meals': mealsJson, 'summary': summary.toJson()};
  }

  // Вспомогательный метод для получения всех записей дня
  List<DiaryEntry> get allEntries {
    return meals.values.expand((entries) => entries).toList();
  }

  @override
  List<Object?> get props => [date, meals, summary];
}

// Ответ для получения записей дневника (новая структура)
class DiaryEntriesResponse extends Equatable {
  final Period period;
  final List<DayData> days;

  const DiaryEntriesResponse({required this.period, required this.days});

  factory DiaryEntriesResponse.fromJson(Map<String, dynamic> json) {
    final daysJson = json['days'] as List<dynamic>? ?? [];
    return DiaryEntriesResponse(period: Period.fromJson(json['period'] ?? {}), days: daysJson.map((day) => DayData.fromJson(day)).toList());
  }

  Map<String, dynamic> toJson() {
    return {'period': period.toJson(), 'days': days.map((day) => day.toJson()).toList()};
  }

  // Вспомогательный метод для получения всех записей за период
  List<DiaryEntry> get allEntries {
    return days.expand((day) => day.allEntries).toList();
  }

  // Вспомогательный метод для получения записей первого дня
  List<DiaryEntry> get entries => days.isNotEmpty ? days.first.allEntries : [];

  // Вспомогательный метод для получения даты первого дня
  String get date => days.isNotEmpty ? days.first.date : '';

  // Вспомогательный метод для получения количества дней
  int get daysCount => days.length;

  @override
  List<Object?> get props => [period, days];
}

class Period extends Equatable {
  final String startDate;
  final String endDate;

  const Period({required this.startDate, required this.endDate});

  factory Period.fromJson(Map<String, dynamic> json) {
    return Period(startDate: json['start_date'] ?? '', endDate: json['end_date'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'start_date': startDate, 'end_date': endDate};
  }

  @override
  List<Object?> get props => [startDate, endDate];
}

class DiarySummary extends Equatable {
  final String date;
  final int daysCount;
  final double totalCalories;
  final double totalProtein;
  final double totalFat;
  final double totalCarbs;
  final Map<String, double> otherNutrients;

  const DiarySummary({
    required this.date,
    required this.daysCount,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalFat,
    required this.totalCarbs,
    required this.otherNutrients,
  });

  factory DiarySummary.fromJson(Map<String, dynamic> json) {
    return DiarySummary(
      date: json['date'] ?? '',
      daysCount: json['days_count'] ?? 1,
      totalCalories: (json['total_calories'] ?? 0).toDouble(),
      totalProtein: (json['total_protein'] ?? 0).toDouble(),
      totalFat: (json['total_fat'] ?? 0).toDouble(),
      totalCarbs: (json['total_carbs'] ?? 0).toDouble(),
      otherNutrients: Map<String, double>.from(json['other_nutrients'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'days_count': daysCount,
      'total_calories': totalCalories,
      'total_protein': totalProtein,
      'total_fat': totalFat,
      'total_carbs': totalCarbs,
      'other_nutrients': otherNutrients,
    };
  }

  @override
  List<Object?> get props => [date, daysCount, totalCalories, totalProtein, totalFat, totalCarbs, otherNutrients];
}

class DiarySummaryResponse extends Equatable {
  final Period period;
  final DiarySummary summary;

  const DiarySummaryResponse({required this.period, required this.summary});

  factory DiarySummaryResponse.fromJson(Map<String, dynamic> json) {
    return DiarySummaryResponse(period: Period.fromJson(json['period'] ?? {}), summary: DiarySummary.fromJson(json['summary'] ?? {}));
  }

  Map<String, dynamic> toJson() {
    return {'period': period.toJson(), 'summary': summary.toJson()};
  }

  @override
  List<Object?> get props => [period, summary];
}

class CopyDiaryRequest extends Equatable {
  final String sourceDate;
  final String targetDate;
  final String? mealType;

  const CopyDiaryRequest({required this.sourceDate, required this.targetDate, this.mealType});

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{'source_date': sourceDate, 'target_date': targetDate};

    if (mealType != null) {
      json['meal_type'] = mealType;
    }

    return json;
  }

  @override
  List<Object?> get props => [sourceDate, targetDate, mealType];
}
