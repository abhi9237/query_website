class OpenRouterChatResponse {
  OpenRouterChatResponse({
    required this.id,
    required this.object,
    required this.created,
    required this.model,
    required this.provider,
    required this.choices,
  });

  final String id;
  final String object;
  final int created;
  final String model;
  final String provider;
  final List<OpenRouterChoice> choices;

  factory OpenRouterChatResponse.fromJson(Map<String, dynamic> json) {
    return OpenRouterChatResponse(
      id: json['id'] as String? ?? '',
      object: json['object'] as String? ?? '',
      created: json['created'] as int? ?? 0,
      model: json['model'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      choices: (json['choices'] as List<dynamic>? ?? [])
          .map((item) => OpenRouterChoice.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class OpenRouterChoice {
  OpenRouterChoice({required this.index, required this.message});

  final int index;
  final OpenRouterMessage message;

  factory OpenRouterChoice.fromJson(Map<String, dynamic> json) {
    return OpenRouterChoice(
      index: json['index'] as int? ?? 0,
      message: OpenRouterMessage.fromJson(
        json['message'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
    );
  }
}

class OpenRouterMessage {
  OpenRouterMessage({
    required this.role,
    required this.content,
    required this.reasoning,
  });

  final String role;
  final String content;
  final String reasoning;

  factory OpenRouterMessage.fromJson(Map<String, dynamic> json) {
    return OpenRouterMessage(
      role: json['role'] as String? ?? '',
      content: json['content'] as String? ?? '',
      reasoning: json['reasoning'] as String? ?? '',
    );
  }
}
