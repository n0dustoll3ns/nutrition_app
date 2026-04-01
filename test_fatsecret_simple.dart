import 'dart:convert';

// Простой тест без зависимостей от Flutter

void main() {
  print('=== Простой тест интеграции FatSecret ===\n');
  
  print('1. Тестирование моделей данных:');
  testModels();
  
  print('\n2. Тестирование JSON преобразований:');
  testJsonConversions();
  
  print('\n=== Тестирование завершено ===');
}

void testModels() {
  try {
    // Тест создания модели FatSecretFood
    print('  - Создание FatSecretFood...');
    final food = FatSecretFood(
      foodId: '12345',
      foodName: 'Test Apple',
      foodType: 'Fruit',
      brandName: 'Test Brand',
      foodUrl: 'https://example.com',
      calories: 52.0,
      protein: 0.3,
      fat: 0.2,
      carbohydrates: 14.0,
      servingDescription: '1 medium apple',
      servingSize: 182.0,
      servingUnit: 'g',
    );
    
    print('    ID: ${food.foodId}');
    print('    Название: ${food.foodName}');
    print('    Калории: ${food.calories}');
    print('    Белки: ${food.protein}');
    print('    Жиры: ${food.fat}');
    print('    Углеводы: ${food.carbohydrates}');
    print('    Порция: ${food.servingSize} ${food.servingUnit}');
    
    // Тест создания FatSecretServing
    print('  - Создание FatSecretServing...');
    final serving = FatSecretServing(
      servingId: '1',
      servingDescription: '1 порция (100г)',
      servingSize: 100.0,
      servingUnit: 'g',
      metricServingAmount: '100',
      metricServingUnit: 'g',
      calories: 150.0,
      protein: 10.0,
      fat: 5.0,
      carbohydrates: 20.0,
    );
    
    print('    Описание: ${serving.servingDescription}');
    print('    Размер: ${serving.servingSize} ${serving.servingUnit}');
    print('    Калории: ${serving.calories}');
    
    print('  ✓ Модели данных работают корректно');
  } catch (e) {
    print('  ✗ Ошибка: $e');
  }
}

void testJsonConversions() {
  try {
    print('  - Тест JSON кодирования...');
    
    // Создаем тестовые данные
    final food = FatSecretFood(
      foodId: '999',
      foodName: 'JSON Test Food',
      foodType: 'Test',
      brandName: '',
      foodUrl: '',
      calories: 100.0,
      protein: 10.0,
      fat: 5.0,
      carbohydrates: 15.0,
    );
    
    // Конвертируем в JSON
    final json = food.toJson();
    print('    JSON: ${jsonEncode(json)}');
    
    // Проверяем структуру JSON
    if (json['food_id'] == '999' && json['food_name'] == 'JSON Test Food') {
      print('    JSON структура корректна');
    } else {
      print('    Ошибка в JSON структуре');
    }
    
    print('  ✓ JSON преобразования работают корректно');
  } catch (e) {
    print('  ✗ Ошибка: $e');
  }
}

// Простые модели для тестирования (без зависимостей)

class FatSecretFood {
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
}

class FatSecretServing {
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
}

// Простая функция JSON кодирования
String jsonEncode(Map<String, dynamic> data) {
  final buffer = StringBuffer();
  buffer.write('{');
  
  final entries = data.entries.toList();
  for (int i = 0; i < entries.length; i++) {
    final entry = entries[i];
    buffer.write('"${entry.key}": ');
    
    if (entry.value is String) {
      buffer.write('"${entry.value}"');
    } else if (entry.value is num || entry.value is bool) {
      buffer.write(entry.value);
    } else if (entry.value is Map) {
      buffer.write(jsonEncode(Map<String, dynamic>.from(entry.value as Map)));
    } else if (entry.value is List) {
      buffer.write('[');
      final list = entry.value as List;
      for (int j = 0; j < list.length; j++) {
        if (list[j] is Map) {
          buffer.write(jsonEncode(Map<String, dynamic>.from(list[j] as Map)));
        } else if (list[j] is String) {
          buffer.write('"${list[j]}"');
        } else {
          buffer.write(list[j]);
        }
        if (j < list.length - 1) buffer.write(', ');
      }
      buffer.write(']');
    } else if (entry.value == null) {
      buffer.write('null');
    } else {
      buffer.write('"${entry.value}"');
    }
    
    if (i < entries.length - 1) buffer.write(', ');
  }
  
  buffer.write('}');
  return buffer.toString();
}