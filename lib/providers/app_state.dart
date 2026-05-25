import 'package:flutter/material.dart';
import 'package:query/common/network/dio_client.dart';
import 'package:query/common/services/chat_api_service.dart';
import 'package:query/common/services/openrouter_chat_api_service.dart';
import 'package:query/models/chat_message.dart';
import 'package:query/models/chat_thread.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppState extends ChangeNotifier {
  AppState()
      : _chatApiService = OpenRouterChatApiService(
          dio: DioClient.createOpenRouterClient(apiKey: ''

          ),
        );

  final SupabaseClient _client = Supabase.instance.client;
  final ChatApiService _chatApiService;
  final List<ChatMessage> _messages = [];
  final List<ChatThread> _threads = [];

  bool _isLoading = false;
  bool _isChatLoading = false;
  bool _hasLoadedChats = false;
  String? _activeChatId;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  List<ChatThread> get threads => List.unmodifiable(_threads);
  bool get isLoading => _isLoading;
  bool get isChatLoading => _isChatLoading;
  bool get hasLoadedChats => _hasLoadedChats;
  String? get activeChatId => _activeChatId;
  User? get currentUser => _client.auth.currentUser;

  Future<void> login({required String email, required String password}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'username': username,
          'first_name': firstName,
          'last_name': lastName,
        },
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _client.auth.signOut();
    _messages.clear();
    _threads.clear();
    _activeChatId = null;
    _hasLoadedChats = false;
    notifyListeners();
  }

  Future<void> loadChatThreads() async {
    if (_hasLoadedChats || currentUser == null) return;

    final data = await _client
        .from('chat_messages')
        .select('chat_id,prompt,created_at')
        .eq('user_id', currentUser!.id)
        .order('created_at', ascending: false);

    final List<Map<String, dynamic>> rows =
        List<Map<String, dynamic>>.from(data as List<dynamic>);

    final seen = <String>{};
    _threads.clear();

    for (final row in rows) {
      final chatId = row['chat_id'] as String? ?? '';
      if (chatId.isEmpty || seen.contains(chatId)) continue;
      seen.add(chatId);

      _threads.add(
        ChatThread(
          chatId: chatId,
          title: (row['prompt'] as String? ?? 'New chat').trim(),
          createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
        ),
      );
    }

    _activeChatId = _threads.isNotEmpty ? _threads.first.chatId : _buildChatId();
    _hasLoadedChats = true;

    if (_threads.isNotEmpty) {
      await openChat(_activeChatId!);
    } else {
      _messages.clear();
      notifyListeners();
    }
  }

  Future<void> startNewChat() async {
    _activeChatId = _buildChatId();
    _messages.clear();
    notifyListeners();
  }

  Future<void> openChat(String chatId) async {
    if (currentUser == null) return;

    _activeChatId = chatId;

    final data = await _client
        .from('chat_messages')
        .select('prompt,content,created_at')
        .eq('user_id', currentUser!.id)
        .eq('chat_id', chatId)
        .order('created_at', ascending: true);

    final List<Map<String, dynamic>> rows =
        List<Map<String, dynamic>>.from(data as List<dynamic>);

    _messages
      ..clear()
      ..addAll(_mapRowsToMessages(rows));

    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || _isChatLoading) return;
    if (currentUser == null) return;

    final userPrompt = text.trim();
    _messages.add(ChatMessage(text: userPrompt, isUser: true));
    _isChatLoading = true;
    notifyListeners();

    try {


      final apiResponse = await _chatApiService.sendChatMessage(
        userMessage: userPrompt,
      );

      final firstChoice = apiResponse.choices.isNotEmpty
          ? apiResponse.choices.first
          : null;

      final assistantContent = firstChoice?.message.content ?? 'No response';
      final assistantReasoning = firstChoice?.message.reasoning;

      _messages.add(
        ChatMessage(
          text: assistantContent,
          isUser: false,
          reasoning: assistantReasoning,
        ),
      );

      final activeId = _activeChatId ?? _buildChatId();
      _activeChatId = activeId;

      await _client.from('chat_messages').insert({
        'chat_id': activeId,
        'user_id': currentUser!.id,
        'prompt': userPrompt,
        'content': assistantContent,
      });

      if (!_threads.any((t) => t.chatId == activeId)) {
        _threads.insert(
          0,
          ChatThread(
            chatId: activeId,
            title: userPrompt,
            createdAt: DateTime.now(),
          ),
        );
      }
    } catch (e) {
      _messages.add(
        ChatMessage(
          text: 'Error: ${e.toString()}',
          isUser: false,
        ),
      );
    } finally {
      _isChatLoading = false;
      notifyListeners();
    }
  }

  List<ChatMessage> _mapRowsToMessages(List<Map<String, dynamic>> rows) {
    final output = <ChatMessage>[];
    for (final row in rows) {
      final prompt = (row['prompt'] as String? ?? '').trim();
      final content = (row['content'] as String? ?? '').trim();

      if (prompt.isNotEmpty) {
        output.add(ChatMessage(text: prompt, isUser: true));
      }
      if (content.isNotEmpty) {
        output.add(ChatMessage(text: content, isUser: false));
      }
    }
    return output;
  }

  String _buildChatId() {
    return 'chat_${DateTime.now().millisecondsSinceEpoch}';
  }
}
