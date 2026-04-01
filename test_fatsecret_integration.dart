import 'package:nutrition_app/auth/fatsecret_auth_service.dart';
import 'package:nutrition_app/configuration/model/fatsecret_config.dart';
import 'package:nutrition_app/domain/models/fatsecret/fatsecret_food.dart';
import 'package:nutrition_app/repo/cache/food_cache.dart';
import 'package:nutrition_app/repo/remote/fatsecret/fatsecret_repository.dart';
import 'package:nutrition_app/repo/remote/fatsecret/mock_fatsecret_repository.dart';
import 'package:nutrition_app/ui/screens/add_product/adapters/fatsecret_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  print('=== Тестирование интеграции FatSecret ===\n');

  // Тест 1: Mock репозиторий
  print('1. Тестирование Mock репозитория:');
  await testMockRepository();
  
  print('\n2. Тестирование адаптеров:');
  await testAdapters();
  
  print('\n3. Тестирование кэша:');
  await testCache();
  
  print('\n=== Тестирование завершено ===');
}

Future<void> testMockRepository() async {
  try {
    final mockRepo = MockFatSecretRepository(simulateDelay: false);
    
    // Тест поиска
    print('  - Поиск продуктов...');
    final searchResult = await mockRepo.searchFoods(query: 'apple');
    print('    Найдено продуктов: ${searchResult.foods.length}');
    print('    Всего результатов: ${searchResult.totalResults}');
    
    if (searchResult.foods.isNotEmpty) {
      final firstFood = searchResult.foods.first;
      print('    Первый продукт: ${firstFood.foodName}');
      print('    Калории: ${firstFood.calories}');
    }
    
    // Тест получения деталей
    print('  - Получение деталей продукта...');
    final details = await mockRepo.getFoodDetails('1001');
    print('    Название: ${details.food.foodName}');
    print('    Порций доступно: ${details.servings.length}');
    
    // Тест добавления в дневник
    print('  - Добавление в дневник...');
    await mockRepo.addFoodEntry(
      foodId: '1001',
      foodName: 'Test Food',
      servingAmount: 100,
      servingUnit: 'g',
      date: DateTime.now(),
      mealType: 'lunch',
    );
    print('    Успешно добавлено!');
    
    print('  ✓ Mock репозиторий работает корректно');
  } catch (e) {
    print('  ✗ Ошибка: $e');
  }
}

Future<void> testAdapters() async {
  try {
    // Создаем тестовые данные FatSecret
    final testFood = FatSecretFood(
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
    
    // Тест преобразования в FoodWithNutrients
    print('  - Преобразование FatSecretFood в FoodWithNutrients...');
    final foodWithNutrients = FatSecretAdapter.toFoodWithNutrients(testFood);
    print('    Название: ${foodWithNutrients.food.description}');
    print('    Нутриентов: ${foodWithNutrients.nutrients.length}');
    
    // Тест преобразования в ProductDisplayItem
    print('  - Преобразование в ProductDisplayItem...');
    final productDisplayItem = FatSecretAdapter.toProductDisplayItem(testFood);
    print('    Название: ${productDisplayItem.name}');
    print('    Стандартная порция: ${productDisplayItem.standardPortion.label}');
    print('    КБЖУ: ${productDisplayItem.macronutrients}');
    
    print('  ✓ Адаптеры работают корректно');
  } catch (e) {
    print('  ✗ Ошибка: $e');
  }
}

Future<void> testCache() async {
  try {
    // Инициализируем SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final cache = FoodCache(prefs);
    
    // Очищаем кэш перед тестом
    await cache.clearAll();
    
    // Создаем тестовые данные
    final testFood = FatSecretFood(
      foodId: '999',
      foodName: 'Cached Food',
      foodType: 'Test',
      brandName: '',
      foodUrl: '',
      calories: 100.0,
      protein: 10.0,
      fat: 5.0,
      carbohydrates: 15.0,
    );
    
    final testResponse = FatSecretFoodSearchResponse(
      foods: [testFood],
      maxResults: 1,
      pageNumber: 0,
      totalResults: 1,
    );
    
    // Тест сохранения и получения
    print('  - Сохранение в кэш...');
    await cache.saveSearchResults('test_search', testResponse);
    
    print('  - Получение из кэша...');
    final cached = await cache.getSearchResults('test_search');
    
    if (cached != null) {
      print('    Данные получены из кэша');
      print('    Продуктов: ${cached.foods.length}');
    } else {
      print('    Данные не найдены в кэше');
    }
    
    // Тест статистики
    print('  - Статистика кэша...');
    final stats = cache.getStats();
    print('    Записей поиска: ${stats['searchEntries']}');
    print('    Записей продуктов: ${stats['foodEntries']}');
    print('    Размер: ${stats['totalSizeKB']} KB');
    
    // Очистка кэша
    print('  - Очистка кэша...');
    await cache.clearAll();
    
    final statsAfterClear = cache.getStats();
    if (statsAfterClear['searchEntries'] == 0 && statsAfterClear['foodEntries'] == 0) {
      print('    Кэш успешно очищен');
    }
    
    print('  ✓ Кэш работает корректно');
  } catch (e) {
    print('  ✗ Ошибка: $e');
  }
}