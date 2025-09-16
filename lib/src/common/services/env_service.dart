import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/development_config.dart';

/// Service to manage environment variables and API keys
class EnvService {
  static const _storage = FlutterSecureStorage();
  static const _customApiKeyKey = 'custom_gemini_api_key';
  static const String _apiKeyKey = 'GEMINI_API_KEY';
  static const String _baseUrlKey = 'GEMINI_BASE_URL';
  static const String _fallbackBaseUrlKey = 'GEMINI_FALLBACK_BASE_URL';
  static const String _modelKey = 'GEMINI_MODEL';
  static bool _isInitialized = false;

  /// Initialize the environment service
  /// Loads the .env file and checks if API key is stored
  static Future<void> init() async {
    if (_isInitialized) return;

    // Load .env file
    await dotenv.load();

    // Check for custom API key
    final customApiKey = await _storage.read(key: _customApiKeyKey);
    if (customApiKey != null && customApiKey.isNotEmpty) {
      dotenv.env[_apiKeyKey] = customApiKey;
    }

    // Determine mock mode using raw env access to avoid getter before init
    final apiKey = dotenv.env[_apiKeyKey];
    if (apiKey == null || apiKey.isEmpty) {
      DevelopmentConfig.useMockResponses = true;
    }

    _isInitialized = true;
  }

  /// Reload the environment variables
  static Future<void> reload() async {
    _isInitialized = false;
    await init();
  }

  /// Get the Gemini API key
  static String? get geminiApiKey {
    _checkInitialization();
    return dotenv.env[_apiKeyKey];
  }

  /// Get the Gemini base URL
  static String get geminiBaseUrl {
    _checkInitialization();
    return dotenv.env[_baseUrlKey] ?? 'https://generativelanguage.googleapis.com/v1beta';
  }

  /// Get the Gemini fallback base URL
  static String get geminiFallbackBaseUrl {
    _checkInitialization();
    return dotenv.env[_fallbackBaseUrlKey] ?? 'https://generativelanguage.googleapis.com/v1beta';
  }

  /// Get the Gemini model
  static String get geminiModel {
    _checkInitialization();
    return dotenv.env[_modelKey] ?? 'gemini-pro';  // Using the standard model name for text generation
  }

  /// Set a custom API key
  static Future<void> setCustomApiKey(String apiKey) async {
    _checkInitialization();
    await _storage.write(key: _customApiKeyKey, value: apiKey);
    dotenv.env[_apiKeyKey] = apiKey;
  }

  /// Get the current model name
  static String get modelName {
    _checkInitialization();
    return dotenv.env[_modelKey] ?? 'gemini-pro-vision';  // Using vision model for image analysis
  }

  /// Check if the service is initialized
  static void _checkInitialization() {
    if (!_isInitialized) {
      throw StateError('EnvService must be initialized before use');
    }
  }

  /// Clear custom API key and revert to default
  static Future<void> clearCustomApiKey() async {
    await _storage.delete(key: _customApiKeyKey);
  }
}
