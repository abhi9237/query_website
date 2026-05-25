import 'package:flutter/material.dart';
import 'package:query/models/chat_thread.dart';

class CurrentChatPanel extends StatelessWidget {
  const CurrentChatPanel({
    super.key,
    required this.threads,
    required this.activeChatId,
    required this.onNewChat,
    required this.onSelectChat,
  });

  final List<ChatThread> threads;
  final String? activeChatId;
  final VoidCallback onNewChat;
  final ValueChanged<String> onSelectChat;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      decoration: const BoxDecoration(
        color: Color(0xFF0D1321),
        border: Border(left: BorderSide(color: Color(0xFF24314A))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 18, 16, 8),
            child: Text(
              'Chats',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFFE2E8F0),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onNewChat,
                icon: const Icon(Icons.add),
                label: const Text('New Chat'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Previous Chats',
              style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: threads.isEmpty
                ? const Center(
                    child: Text(
                      'No chats yet',
                      style: TextStyle(color: Color(0xFF94A3B8)),
                    ),
                  )
                : ListView.builder(
                    itemCount: threads.length,
                    itemBuilder: (context, index) {
                      final thread = threads[index];
                      final isActive = thread.chatId == activeChatId;

                      return ListTile(
                        onTap: () => onSelectChat(thread.chatId),
                        selected: isActive,
                        selectedTileColor: const Color(0xFF1A2438),
                        dense: true,
                        leading: const Icon(
                          Icons.chat_bubble_outline,
                          size: 16,
                          color: Color(0xFFBAE6FD),
                        ),
                        title: Text(
                          thread.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFFCBD5E1)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
