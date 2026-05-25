import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:query/providers/app_state.dart';
import 'package:query/widgets/chat/chat_input.dart';
import 'package:query/widgets/chat/chat_messages_list.dart';
import 'package:query/widgets/chat/current_chat_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _chatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadChatThreads();
    });
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Chat Workspace'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Center(
              child: Text(
                user?.email ?? '',
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
            ),
          ),
          IconButton(
            onPressed: () => context.read<AppState>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0B1020), Color(0xFF090D16)],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Expanded(
                        child: ChatMessagesList(messages: appState.messages),
                      ),
                      ChatInput(
                        controller: _chatController,
                        onSend: _sendMessage,
                        isLoading: appState.isChatLoading,
                      ),
                    ],
                  ),
                ),
                if (isWide)
                  CurrentChatPanel(
                    threads: appState.threads,
                    activeChatId: appState.activeChatId,
                    onNewChat: () => context.read<AppState>().startNewChat(),
                    onSelectChat: (chatId) =>
                        context.read<AppState>().openChat(chatId),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _chatController.text;
    _chatController.clear();
    await context.read<AppState>().sendMessage(text);
  }
}
