import 'package:dio/dio.dart';
import 'package:query/common/models/openrouter_chat_models.dart';
import 'package:query/common/services/chat_api_service.dart';

class OpenRouterChatApiService implements ChatApiService {
  OpenRouterChatApiService({required Dio dio}) : _dio = dio;

  final Dio _dio;

  @override
  Future<OpenRouterChatResponse> sendChatMessage({
    required String userMessage,
  }) async {
    final response = await _dio.post(
      '/chat/completions',
      data: {
        'model': 'baidu/cobuddy:free',
        'messages': [
          {'role': 'user', 'content': userMessage},
        ],
        'reasoning': {'enabled': true},
      },
    );

    return OpenRouterChatResponse.fromJson(response.data as Map<String, dynamic>);
  }
}
