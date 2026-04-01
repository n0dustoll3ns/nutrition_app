# Интеграция с FatSecret API

## Обзор

Эта документация описывает интеграцию приложения Nutrition App с FatSecret API для замены текущего сервиса поиска продуктов и ведения дневника питания.

## Архитектура

### Компоненты

1. **FatSecretConfig** - конфигурация API ключей и URLs
2. **FatSecretAuthService** - OAuth 2.0 Implicit Flow аутентификация
3. **FatSecretRepository** - основной репозиторий для работы с API
4. **MockFatSecretRepository** - mock для тестирования без реального API
5. **FoodCache** - кэширование данных о продуктах
6. **FatSecretAdapter** - адаптеры для преобразования данных
7. **AddProductFatSecretViewModel** - ViewModel для UI

### Модели данных

- `FatSecretFood` - базовая информация о продукте
- `FatSecretFoodDetails` - детальная информация с порциями
- `FatSecretServing` - информация о порции
- `FatSecretFoodSearchResponse` - ответ на поиск продуктов

## Настройка

### 1. Получение API ключей

1. Зарегистрируйтесь на [FatSecret Platform](https://platform.fatsecret.com/)
2. Создайте новое приложение
3. Получите Consumer Key и Consumer Secret
4. Настройте Redirect URL: `nutritionapp://oauth-callback`

### 2. Конфигурация приложения

Откройте файл `lib/configuration/model/fatsecret_config.dart` и замените значения:

```dart
class DevFatSecretConfig extends FatSecretConfig {
  DevFatSecretConfig()
      : super(
          consumerKey: 'ВАШ_CONSUMER_KEY',
          consumerSecret: 'ВАШ_CONSUMER_SECRET',
        );
}
```

### 3. Настройка deep linking (для Android)

Добавьте в `android/app/src/main/AndroidManifest.xml`:

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="nutritionapp" android:host="oauth-callback" />
</intent-filter>
```

### 4. Настройка deep linking (для iOS)

Добавьте в `ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>nutritionapp</string>
        </array>
    </dict>
</array>
```

## Использование

### 1. Инициализация

```dart
// Использование mock репозитория для тестирования
final viewModel = AddProductFatSecretViewModel(
  diManager: diManager,
  selectedDate: DateTime.now(),
  useMockRepository: true, // Используйте false для реального API
);
```

### 2. Поиск продуктов

```dart
// Обновление запроса поиска (debounce 500ms)
viewModel.updateSearchQuery('apple');

// Получение результатов
final results = viewModel.searchResults;
final isSearching = viewModel.isSearching;
final error = viewModel.searchError;
```

### 3. Аутентификация

```dart
// Проверка аутентификации
if (!viewModel.isAuthenticated) {
  final authenticated = await viewModel.authenticate();
  if (!authenticated) {
    // Показать UI для аутентификации
  }
}
```

### 4. Добавление продукта в дневник

```dart
// Быстрое добавление (стандартная порция)
await viewModel.addProductQuick(product);

// Добавление с кастомным количеством
await viewModel.addProductWithAmount(product, 150, 'g');
```

### 5. Работа с кэшем

```dart
// Очистка кэша
await viewModel.clearCache();

// Получение статистики кэша
final stats = viewModel.getCacheStats();
```

## Тестирование

### Mock режим

Для тестирования без реального API используйте mock репозиторий:

```dart
final viewModel = AddProductFatSecretViewModel(
  diManager: diManager,
  selectedDate: DateTime.now(),
  useMockRepository: true,
);
```

Mock репозиторий:
- Генерирует тестовые данные
- Имитирует задержки сети
- Не требует аутентификации
- Логирует операции в консоль

### Запуск тестов

```bash
# Простой тест моделей данных
dart test_fatsecret_simple.dart

# Полный тест интеграции (требует Flutter)
dart test_fatsecret_integration.dart
```

## Особенности реализации

### OAuth 2.0 Implicit Flow

Используется Implicit Flow как более простой вариант:
- Токен передается в URL fragment
- Не требует server-side компонента
- Токен нельзя обновить без повторной авторизации

### Кэширование

- Результаты поиска: 24 часа
- Детали продуктов: 7 дней
- Автоматическая очистка устаревших данных
- Статистика использования

### Обработка ошибок

- Проверка аутентификации перед запросами
- Обработка сетевых ошибок и таймаутов
- Кэширование для уменьшения запросов к API
- Подробное логирование

## Миграция с текущего сервиса

### Изменения в коде

1. Замените `AddProductViewModel` на `AddProductFatSecretViewModel`
2. Обновите импорты моделей данных
3. Настройте конфигурацию FatSecret
4. Реализуйте UI для аутентификации OAuth

### Совместимость данных

- Модели данных преобразуются через `FatSecretAdapter`
- Сохранена совместимость с `ProductDisplayItem`
- Поддержка стандартных порций и нутриентов

## Ограничения FatSecret API

1. **Rate limiting** - ограничения на количество запросов
2. **Только OAuth 2.0** - не поддерживает простые API ключи
3. **Нет сводки дня** - через API нельзя получить дневную статистику
4. **Токен нельзя обновить** - требуется повторная авторизация

## Дальнейшее развитие

1. **Переход на Authorization Code Flow** - более безопасная аутентификация
2. **Локальный дневник** - синхронизация с FatSecret как дополнительная опция
3. **Офлайн-режим** - использование кэшированных данных
4. **Статистика** - локальный расчет дневной статистики

## Устранение неполадок

### Ошибка аутентификации

1. Проверьте Consumer Key и Consumer Secret
2. Убедитесь, что Redirect URL настроен правильно
3. Проверьте настройки deep linking

### Ошибки сети

1. Проверьте подключение к интернету
2. Убедитесь, что FatSecret API доступен
3. Проверьте логи для деталей ошибки

### Проблемы с кэшем

1. Очистите кэш: `viewModel.clearCache()`
2. Проверьте разрешения на запись в хранилище
3. Проверьте статистику кэша для диагностики

## Контакты

- Документация FatSecret: https://platform.fatsecret.com/api/
- Поддержка API: https://platform.fatsecret.com/support
- Исходный код: интеграция находится в папке `lib/`