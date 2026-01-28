import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/message_model.dart';
import '../../domain/providers/chat_providers.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  const ChatDetailScreen({
    super.key,
    required this.chatId,
  });

  final String chatId;

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  late final TextEditingController _controller;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Для просмотра чата необходимо авторизоваться.')),
      );
    }

    final chatAsync = ref.watch(chatDetailsProvider(widget.chatId));
    final messagesAsync = ref.watch(chatMessagesProvider(widget.chatId));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: chatAsync.when(
          data: (chat) {
            final other = chat?.getOtherParticipant(currentUser.id);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(other?.name ?? 'Чат'),
                if (other != null)
                  Text(
                    other.getLastSeenText(),
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
              ],
            );
          },
          loading: () => const Text('Загрузка...'),
          error: (_, __) => const Text('Чат'),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                final hasUnread = messages.any(
                  (message) =>
                      message.senderId != currentUser.id &&
                      !message.isReadBy(currentUser.id),
                );
                if (hasUnread) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ref
                        .read(chatRepositoryProvider)
                        .markAllMessagesAsRead(widget.chatId, currentUser.id);
                  });
                }

                return _MessagesList(
                  currentUserId: currentUser.id,
                  messages: messages,
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Не удалось загрузить сообщения.\n${error.toString()}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          _MessageInput(
            controller: _controller,
            sending: _sending,
            onSend: (text) async {
              if (text.trim().isEmpty) return;
              setState(() => _sending = true);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await ref.read(chatRepositoryProvider).sendMessage(
                      chatId: widget.chatId,
                      senderId: currentUser.id,
                      content: text.trim(),
                      type: MessageType.text,
                    );
                _controller.clear();
              } catch (e) {
                if (!mounted) return;
                messenger
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('Не удалось отправить сообщение: $e'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              } finally {
                if (mounted) setState(() => _sending = false);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MessagesList extends StatelessWidget {
  const _MessagesList({
    required this.currentUserId,
    required this.messages,
  });

  final String currentUserId;
  final List<MessageModel> messages;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return const Center(
        child: Text('Начните переписку первым.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      reverse: true,
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        final isMine = message.senderId == currentUserId;
        return Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            decoration: BoxDecoration(
              color: isMine
                  ? AppTheme.primaryColor.withValues(alpha: 0.12)
                  : Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.getDisplayContent(),
                  style: TextStyle(
                    color: isMine ? AppTheme.primaryColor : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message.getFormattedTime(),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isMine)
                      Text(
                        message.getStatusIcon(),
                        style: TextStyle(
                          fontSize: 11,
                          color: message.status == MessageStatus.read
                              ? AppTheme.primaryColor
                              : Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MessageInput extends StatelessWidget {
  const _MessageInput({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'Сообщение...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: sending ? null : () => onSend(controller.text),
              child: sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
