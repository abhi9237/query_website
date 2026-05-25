import 'package:query/common/models/openrouter_chat_models.dart';

abstract class ChatApiService {
  Future<OpenRouterChatResponse> sendChatMessage({required String userMessage});
}
