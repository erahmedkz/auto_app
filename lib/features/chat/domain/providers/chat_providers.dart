/// Chat Providers - PostgreSQL Backend
/// ====================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// ====================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/auth_provider.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../repositories/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return ChatRepositoryImpl(apiService: apiService);
});

final userChatsStreamProvider =
    StreamProvider.autoDispose<List<ChatModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return const Stream<List<ChatModel>>.empty();
  }
  return ref.watch(chatRepositoryProvider).watchUserChats(user.id);
});

final chatDetailsProvider =
    StreamProvider.autoDispose.family<ChatModel?, String>((ref, chatId) {
  if (chatId.isEmpty) {
    return const Stream<ChatModel?>.empty();
  }
  return ref.watch(chatRepositoryProvider).watchChat(chatId);
});

final chatMessagesProvider =
    StreamProvider.autoDispose.family<List<MessageModel>, String>((ref, chatId) {
  if (chatId.isEmpty) {
    return const Stream<List<MessageModel>>.empty();
  }
  return ref.watch(chatRepositoryProvider).watchChatMessages(chatId);
});
