sealed class IFatSecretConfig {
  String get consumerKey;
  String get consumerSecret;
  String get oauthUrl;
  String get apiUrl;
  String get redirectUrl;
  
  const IFatSecretConfig();
}

class FatSecretConfig extends IFatSecretConfig {
  @override
  final String consumerKey;
  @override
  final String consumerSecret;
  
  @override
  String get oauthUrl => 'https://www.fatsecret.com/oauth/authorize';
  
  @override
  String get apiUrl => 'https://platform.fatsecret.com/rest/server.api';
  
  @override
  String get redirectUrl => 'nutritionapp://oauth-callback';
  
  const FatSecretConfig({
    required this.consumerKey,
    required this.consumerSecret,
  });
}

// Конфигурация для разработки (используйте свои ключи)
class DevFatSecretConfig extends FatSecretConfig {
  DevFatSecretConfig()
      : super(
          consumerKey: 'YOUR_CONSUMER_KEY_HERE',
          consumerSecret: 'YOUR_CONSUMER_SECRET_HERE',
        );
}

// Конфигурация для продакшена
class ProdFatSecretConfig extends FatSecretConfig {
  ProdFatSecretConfig()
      : super(
          consumerKey: 'YOUR_PROD_CONSUMER_KEY_HERE',
          consumerSecret: 'YOUR_PROD_CONSUMER_SECRET_HERE',
        );
}