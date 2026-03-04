import 'package:equatable/equatable.dart';

class DiaryEntry extends Equatable {
  final String id;
  final String userId;
  final int? fdcId;
  final String? customFoodName;
  final double quantity;
  final String unit;
  final double amountGrams;
  final String mealType;
  final String date;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DiaryEntry({
    required this.id,
    required this.userId,
    this.fdcId,
    this.customFoodName,
    required this.quantity,
    required this.unit,
    required this.amountGrams,
    required this.mealType,
    required this.date,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      fdcId: json['fdc_id'],
      customFoodName: json['custom_food_name'],
      quantity: (json['quantity'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
      amountGrams: (json['amount_grams'] ?? 0).toDouble(),
      mealType: json['meal_type'] ?? '',
      date: json['date'] ?? '',
      notes: json['notes'],
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'fdc_id': fdcId,
      'custom_food_name': customFoodName,
      'quantity': quantity,
      'unit': unit,
      'amount_grams': amountGrams,
      'meal_type': mealType,
      'date': date,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    fdcId,
    customFoodName,
    quantity,
    unit,
    amountGrams,
    mealType,
    date,
    notes,
    createdAt,
    updatedAt,
  ];
}

class CreateDiaryEntryRequest extends Equatable {
  final int? fdcId;
  final String? customFoodName;
  final double quantity;
  final String unit;
  final double amountGrams;
  final String mealType;
  final String date;
  final String? notes;

  const CreateDiaryEntryRequest({
    this.fdcId,
    this.customFoodName,
    required this.quantity,
    required this.unit,
    required this.amountGrams,
    required this.mealType,
    required this.date,
    this.notes,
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
    if (notes != null) {
      json['notes'] = notes;
    }

    return json;
  }

  @override
  List<Object?> get props => [
    fdcId,
    customFoodName,
    quantity,
    unit,
    amountGrams,
    mealType,
    date,
    notes,
  ];
}

class UpdateDiaryEntryRequest extends CreateDiaryEntryRequest {
  const UpdateDiaryEntryRequest({
    super.fdcId,
    super.customFoodName,
    required super.quantity,
    required super.unit,
    required super.amountGrams,
    required super.mealType,
    required super.date,
    super.notes,
  });
}

class DiaryEntriesResponse extends Equatable {
  final List<DiaryEntry> entries;
  final String date;
  final int daysCount;

  const DiaryEntriesResponse({
    required this.entries,
    required this.date,
    required this.daysCount,
  });

  factory DiaryEntriesResponse.fromJson(Map<String, dynamic> json) {
    return DiaryEntriesResponse(
      entries:
          (json['entries'] as List<dynamic>?)
              ?.map((e) => DiaryEntry.fromJson(e))
              .toList() ??
          [],
      date: json['date'] ?? '',
      daysCount: json['days_count'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'entries': entries.map((e) => e.toJson()).toList(),
      'date': date,
      'days_count': daysCount,
    };
  }

  @override
  List<Object?> get props => [entries, date, daysCount];
}

class Period extends Equatable {
  final String startDate;
  final String endDate;

  const Period({
    required this.startDate,
    required this.endDate,
  });

  factory Period.fromJson(Map<String, dynamic> json) {
    return Period(
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start_date': startDate,
      'end_date': endDate,
    };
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
  List<Object?> get props => [
    date,
    daysCount,
    totalCalories,
    totalProtein,
    totalFat,
    totalCarbs,
    otherNutrients,
  ];
}

class DiarySummaryResponse extends Equatable {
  final Period period;
  final DiarySummary summary;

  const DiarySummaryResponse({
    required this.period,
    required this.summary,
  });

  factory DiarySummaryResponse.fromJson(Map<String, dynamic> json) {
    return DiarySummaryResponse(
      period: Period.fromJson(json['period'] ?? {}),
      summary: DiarySummary.fromJson(json['summary'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'period': period.toJson(),
      'summary': summary.toJson(),
    };
  }

  @override
  List<Object?> get props => [period, summary];
}

class CopyDiaryRequest extends Equatable {
  final String sourceDate;
  final String targetDate;
  final String? mealType;

  const CopyDiaryRequest({
    required this.sourceDate,
    required this.targetDate,
    this.mealType,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'source_date': sourceDate,
      'target_date': targetDate,
    };

    if (mealType != null) {
      json['meal_type'] = mealType;
    }

    return json;
  }

  @override
  List<Object?> get props => [sourceDate, targetDate, mealType];
}
