import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_model.dart';
import '../../domain/providers/chat_providers.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Чаты'),
      ),
      body: currentUser == null
          ? _Unauthorized(onLogin: () => context.go(AppRoutes.login))
          : ref.watch(userChatsStreamProvider).when(
                data: (chats) {
                  if (chats.isEmpty) {
                    return const _EmptyState();
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemBuilder: (context, index) {
                      final chat = chats[index];
                      final other = chat.getOtherParticipant(currentUser.id);
                      return _ChatTile(
                        chat: chat,
                        currentUserId: currentUser.id,
                        other: other,
                        onTap: () => context.go('${AppRoutes.chatList}/${chat.id}'),
                      );
                    },
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemCount: chats.length,
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _ErrorState(
                  message: 'Не удалось загрузить чаты.\n${error.toString()}',
                  onRetry: () => ref.invalidate(userChatsStreamProvider),
                ),
              ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({
    required this.chat,
    required this.currentUserId,
    required this.other,
    required this.onTap,
  });

  final ChatModel chat;
  final String currentUserId;
  final ParticipantInfo? other;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = chat.getUnreadCount(currentUserId);
    final lastMessage = chat.lastMessage ?? 'Нет сообщений';

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.15),
        backgroundImage:
            other?.avatarUrl != null ? NetworkImage(other!.avatarUrl!) : null,
        child: other?.avatarUrl == null
            ? Text(
                (other?.name ?? 'U').substring(0, 1).toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
              )
            : null,
      ),
      title: Text(
        other?.name ?? 'Пользователь',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            chat.getFormattedLastMessageTime(),
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
      trailing: unread > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                unread.toString(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : null,
    );
  }
}

class _Unauthorized extends StatelessWidget {
  const _Unauthorized({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.chat_outlined, size: 64, color: AppTheme.primaryColor),
          const SizedBox(height: 16),
          const Text(
            'Авторизуйтесь, чтобы вести переписку',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Чаты доступны только зарегистрированным пользователям.',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: onLogin, child: const Text('Войти')),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.chat_bubble_outline, size: 64, color: AppTheme.primaryColor),
          const SizedBox(height: 16),
          const Text(
            'Пока нет диалогов',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Найдите интересующее объявление и начните чат с продавцом.',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Попробовать снова')),
          ],
        ),
      ),
    );
  }
}
