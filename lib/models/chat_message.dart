class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    this.reasoning,
  });

  final String text;
  final bool isUser;
  final String? reasoning;
}
