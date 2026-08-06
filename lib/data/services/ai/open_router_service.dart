import 'package:dio/dio.dart';
import 'package:flash_forge_ai/core/constants/app_constants.dart';
import 'package:flash_forge_ai/core/constants/env_keys.dart';
import 'package:flash_forge_ai/core/errors/app_expections.dart';

class OpenRouterService {
  final Dio _dio;

  OpenRouterService({Dio? dio}) : _dio = dio ?? _buildDio();

  static Dio _buildDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConstants.openRouterBaseUrl,
        connectTimeout: Duration(
          seconds: AppConstants.generationTimeOutSeconds,
        ),
        receiveTimeout: Duration(
          seconds: AppConstants.generationTimeOutSeconds,
        ),
        headers: {
          'Authorization': 'Bearer ${EnvKeys.openRouterApiKey}',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  Future<String> genrateFlashCardFromTopic(String topic) async {
    final prompt = _buildPrompt(topic);

    Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        '/chat/completions',
        data: {
          'model': EnvKeys.openRouterDefaultModel,
          'max_tokens': AppConstants.maxTokenRequest,
          'messages': [
            {'role': "user", 'content': prompt},
          ],
        },
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }

    final content =
        response.data?['choices']?[0]?['message']?['content'] as String?;

    if (content == null || content.trim().isEmpty) {
      throw const GenerationApiException('Empty response from Ai');
    }

    return content;
  }

  String _buildPrompt(String topic){
    return '''
    Generate ${AppConstants.minCardsPerDeck}-${AppConstants.maxCardsPerDecks} educational flashcards about the following topic.
 
Format each flashcard EXACTLY like this, with nothing else before or after:
Q: <question>
A: <answer>
 
Topic:
$topic
 ''';
  }


  AppException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const GenerationTimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
        return GenerationApiException(
          'Status ${e.response?.statusCode}: ${e.response?.data}',
        );
      default:
        return GenerationApiException(e.message ?? 'Request failed.');
    }
  }
}
