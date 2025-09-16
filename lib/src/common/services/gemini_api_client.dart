import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:dio/dio.dart';
import '../models/meal_analysis_response.dart';
import '../models/meal_plan_response.dart';
import 'gemini_api_exception.dart';
import '../config/development_config.dart';
import 'env_service.dart';
import 'mock_data_service.dart';

class GeminiApiClient {
  final _dio = Dio();
  static const int _maxRetries = 3;
  static const Duration _initialBackoff = Duration(seconds: 2);

  static String? lastRequestUrl;
  static String? lastRequestModel;
  static String? lastErrorMessage;
  static int? lastStatusCode;
  static String? lastResponseSnippet;

  String _sanitizeModel(String model) => model.replaceAll('-latest', '');

  Future<Response<dynamic>> _attemptGenerate({
    required String baseUrl,
    required String model,
    required String apiKey,
    required Map<String, dynamic> payload,
  }) async {
    return _dio.post(
      '$baseUrl/models/$model:generateContent',
      queryParameters: {'key': apiKey},
      data: payload,
      options: Options(
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        validateStatus: (code) => code != null && code < 500,
      ),
    );
  }

  GeminiApiClient() {
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
      requestHeader: DevelopmentConfig.enableDebugLogs,
      responseHeader: DevelopmentConfig.enableDebugLogs,
    ));
  }

  static Map<String, dynamic> debugSnapshot() => {
        'url': lastRequestUrl,
        'model': lastRequestModel,
        'status': lastStatusCode,
        'error': lastErrorMessage,
        'responseSnippet': lastResponseSnippet,
      }..removeWhere((k, v) => v == null);

  Future<T> _executeWithRetry<T>({
    required Future<T> Function() operation,
    int retryCount = 0,
  }) async {
    try {
      return await operation();
    } on DioException catch (e) {
      if (e.response?.statusCode == 429) {
        if (retryCount >= _maxRetries) {
          throw GeminiApiException(
            message: 'Rate limit exceeded after $_maxRetries retries',
            statusCode: 429,
          );
        }

        final delay = _initialBackoff * (1 << retryCount);
        if (DevelopmentConfig.enableDebugLogs) {
          // ignore: avoid_print
          print('[Gemini] Rate limited. Retrying after ${delay.inSeconds}s');
        }

        await Future.delayed(delay);
        return _executeWithRetry(
          operation: operation,
          retryCount: retryCount + 1,
        );
      }
      rethrow;
    }
  }

  Future<MealAnalysisResponse> analyzeMeal({required File image}) async {
    if (DevelopmentConfig.useMockResponses) {
      return await MockDataService.getMockMealAnalysis();
    }

    final apiKey = EnvService.geminiApiKey;
    if (apiKey == null || apiKey.isEmpty) {
      throw GeminiApiException(message: 'API key not found');
    }

    await _ensureHostResolvable();
    final baseUrlOriginal = EnvService.geminiBaseUrl;
    final modelOriginal = EnvService.geminiModel;
    var baseUrl = baseUrlOriginal;
    var model = modelOriginal;
    final sanitizedModel = _sanitizeModel(modelOriginal);

    // Build payload once
    final bytes = await image.readAsBytes();
    final base64Image = base64Encode(bytes);
    final mimeType = _detectMimeType(image.path);
    final payload = _buildVisionRequest(base64Image, mimeType);

    lastRequestModel = modelOriginal;
    lastRequestUrl = '$baseUrl/models/$modelOriginal:generateContent';

    Response resp = await _attemptGenerate(
      baseUrl: baseUrl,
      model: model,
      apiKey: apiKey,
      payload: payload,
    );
    lastStatusCode = resp.statusCode;
    lastResponseSnippet = resp.data?.toString().substring(0, resp.data.toString().length.clamp(0, 800));

    if (resp.statusCode == 404) {
      // Try v1beta if using v1
      if (baseUrl.contains('/v1/') && !baseUrl.contains('v1beta')) {
        baseUrl = baseUrl.replaceFirst('/v1', '/v1beta');
        resp = await _attemptGenerate(baseUrl: baseUrl, model: model, apiKey: apiKey, payload: payload);
      }
    }
    if (resp.statusCode == 404 && model != sanitizedModel) {
      model = sanitizedModel;
      lastRequestModel = model;
      lastRequestUrl = '$baseUrl/models/$model:generateContent';
      resp = await _attemptGenerate(baseUrl: baseUrl, model: model, apiKey: apiKey, payload: payload);
      lastStatusCode = resp.statusCode;
      lastResponseSnippet = resp.data?.toString().substring(0, resp.data.toString().length.clamp(0, 800));
    }

    final status = resp.statusCode ?? 0;
    final bodyString = resp.data?.toString() ?? '';
    if (status == 404) { lastErrorMessage = 'Model $model unsupported (404)'; }
    if (status == 429) { lastErrorMessage = 'Quota exceeded (429)'; }
    if (status != 200 && status != 429 && status != 404) { lastErrorMessage = 'Status $status'; }

    if (status == 404) {
      throw GeminiApiException(message: 'Model $model unsupported (404)', statusCode: status, responseData: bodyString);
    }
    if (status == 429) {
      throw GeminiApiException(message: 'Quota exceeded (429)', statusCode: status, responseData: bodyString);
    }
    if (status != 200) {
      throw GeminiApiException(message: 'Status $status', statusCode: status, responseData: bodyString);
    }
    final text = _extractResponseText(resp.data);
    if (text == null || text.trim().isEmpty) {
      throw GeminiApiException(message: 'Empty response');
    }
    return MealAnalysisResponse.fromFlexible(text);
  }

  Future<MealPlanResponse> generateMealPlan({
    required Map<String, dynamic> preferences,
  }) async {
    if (DevelopmentConfig.useMockResponses) {
      return await MockDataService.getMockMealPlan();
    }

    final apiKey = EnvService.geminiApiKey;
    if (apiKey == null || apiKey.isEmpty) {
      throw GeminiApiException(message: 'API key not found');
    }

    final baseUrlOriginal = EnvService.geminiBaseUrl;
    final modelOriginal = EnvService.geminiModel;
    var baseUrl = baseUrlOriginal;
    var model = modelOriginal;
    final sanitizedModel = _sanitizeModel(modelOriginal);

    if (DevelopmentConfig.enableDebugLogs) {
      print('[Gemini] Using model=$model baseUrl=$baseUrl');
    }

    final payload = {
      'contents': [
        {
          'parts': [
            {
              'text': '''Generate a 7-day meal plan with these requirements:\n${_formatPreferences(preferences)}\n\nFormat each day exactly like this:\n## Day 1\n- Breakfast - [Meal Name] - [Calories] calories\n- Lunch - [Meal Name] - [Calories] calories\n- Dinner - [Meal Name] - [Calories] calories\n\nIngredients for Day 1:\n- List ingredients for each meal\n\n(Repeat for all 7 days)\n\nRules:\n1. Daily total must equal ${preferences['calorieTarget']} calories\n2. Follow all diet requirements\n3. Match ratios: P30% C50% F20%'''
            }
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.3,
        'topK': 32,
        'topP': 0.8,
        'maxOutputTokens': 2048,
      }
    };

    lastRequestModel = modelOriginal;
    lastRequestUrl = '$baseUrl/models/$modelOriginal:generateContent';

    Response resp = await _attemptGenerate(
      baseUrl: baseUrl,
      model: model,
      apiKey: apiKey,
      payload: payload,
    );
    lastStatusCode = resp.statusCode;
    lastResponseSnippet = resp.data?.toString().substring(0, resp.data.toString().length.clamp(0, 800));

    if (resp.statusCode == 404) {
      if (baseUrl.contains('/v1/') && !baseUrl.contains('v1beta')) {
        baseUrl = baseUrl.replaceFirst('/v1', '/v1beta');
        if (DevelopmentConfig.enableDebugLogs) {
          print('[Gemini] Retrying with v1beta baseUrl=$baseUrl');
        }
        resp = await _attemptGenerate(baseUrl: baseUrl, model: model, apiKey: apiKey, payload: payload);
      }
    }
    if (resp.statusCode == 404 && model != sanitizedModel) {
      model = sanitizedModel;
      lastRequestModel = model;
      lastRequestUrl = '$baseUrl/models/$model:generateContent';
      resp = await _attemptGenerate(baseUrl: baseUrl, model: model, apiKey: apiKey, payload: payload);
      lastStatusCode = resp.statusCode;
      lastResponseSnippet = resp.data?.toString().substring(0, resp.data.toString().length.clamp(0, 800));
    }
    if (resp.statusCode != 200) {
      lastErrorMessage = 'Meal plan failure ${resp.statusCode}';
    } else {
      lastErrorMessage = null;
    }

    // Extract generative text and parse
    String? text;
    try {
      text = resp.data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
    } catch (_) {
      text = null;
    }
    if (text == null || text.trim().isEmpty) {
      throw GeminiApiException(message: 'Empty generative response');
    }

    return MealPlanResponse.fromGenerativeResponse(text);
  }

  String _formatPreferences(Map<String, dynamic> preferences) {
    final buffer = StringBuffer();

    // Handle dietary preference enum value
    final dietaryPref = preferences['dietaryPreference'] as String? ?? 'all';
    buffer.writeln('Dietary Preference: ${dietaryPref.replaceAll('_', ' ')}');
    buffer.writeln('Daily Calorie Target: ${preferences['calorieTarget']}');

    if (preferences['allergies'] != null && (preferences['allergies'] as List).isNotEmpty) {
      buffer.writeln('Allergies: ${(preferences['allergies'] as List).join(', ')}');
    }

    if (preferences['macroRatios'] != null) {
      final macros = preferences['macroRatios'] as Map<String, dynamic>;
      buffer.writeln('Macro Ratios:');
      buffer.writeln('- Protein: ${(macros['proteinRatio'] * 100).toStringAsFixed(0)}%');
      buffer.writeln('- Carbs: ${(macros['carbsRatio'] * 100).toStringAsFixed(0)}%');
      buffer.writeln('- Fat: ${(macros['fatRatio'] * 100).toStringAsFixed(0)}%');
    }

    // Handle meal type enum values
    if (preferences['includedMeals'] != null) {
      final meals = (preferences['includedMeals'] as List)
          .map((m) => (m as String).replaceAll('_', ' '))
          .toList();
      buffer.writeln('Included Meals: ${meals.join(', ')}');
    }

    return buffer.toString();
  }

  String? _extractResponseText(Map<String, dynamic> data) {
    try {
      return data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
    } catch (e) {
      return null;
    }
  }

  String _detectMimeType(String path) {
    final ext = path.toLowerCase().split('.').last;
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      default:
        return 'image/jpeg';
    }
  }

  Map<String, dynamic> _buildVisionRequest(String base64Image, String mimeType) => {
    'contents': [
      {
        'parts': [
          {
            'text': '''You are a nutrition analysis assistant. Analyze the meal photo and return concise structured data with:
              - Meal name/short description
              - Nutrition facts (numeric values only)
              - Ingredients list (bullet points)
              - Short cooking steps (if possible)'''
          },
          {
            'inline_data': {
              'mime_type': mimeType,
              'data': base64Image,
            }
          }
        ]
      }
    ],
    'generationConfig': {
      'temperature': 0.15,
      'topK': 32,
      'topP': 0.9,
      'maxOutputTokens': 1024,
    }
  };

  Future<void> _ensureHostResolvable() async {
    try {
      final list = await InternetAddress.lookup('generativelanguage.googleapis.com').timeout(const Duration(seconds: 4));
      if (list.isEmpty) {
        throw GeminiApiException(message: 'DNS lookup returned no IPs');
      }
    } on SocketException {
      throw GeminiApiException(message: 'Network unreachable: DNS failure');
    } on TimeoutException {
      throw GeminiApiException(message: 'DNS lookup timeout');
    }
  }
}
