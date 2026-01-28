/// Chat Repository - PostgreSQL Backend
/// =====================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// =====================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../../../../core/services/api_service.dart';

abstract class ChatRepository {
  Future<String> createChat({
    required String currentUserId,
    required String otherUserId,
    required String carId,
    required String carTitle,
    required String carImageUrl,
    required double carPrice,
  });
  Future<ChatModel?> getChat(String chatId);
  Future<List<ChatModel>> getUserChats(String userId);
  Future<ChatModel?> getChatBetweenUsers(String userId1, String userId2, String carId);
  Future<void> updateChat(String chatId, Map<String, dynamic> data);
  Future<void> deleteChat(String chatId);
  Future<void> markChatAsRead(String chatId, String userId);
  Future<void> updateTypingStatus(String chatId, String userId, bool isTyping);
  Future<void> updateLastSeen(String chatId, String userId);
  Future<String> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    required MessageType type,
    List<String>? imageUrls,
    String? replyToId,
    Map<String, dynamic>? metadata,
  });
  Future<List<MessageModel>> getChatMessages(String chatId, {int limit = 50, String? lastMessageId});
  Future<void> updateMessage(String chatId, String messageId, String newContent);
  Future<void> deleteMessage(String chatId, String messageId);
  Future<void> markMessageAsRead(String chatId, String messageId, String userId);
  Future<void> markAllMessagesAsRead(String chatId, String userId);
  Stream<List<ChatModel>> watchUserChats(String userId);
  Stream<ChatModel?> watchChat(String chatId);
  Stream<List<MessageModel>> watchChatMessages(String chatId);
  Stream<int> watchUnreadCount(String userId);
}

class ChatRepositoryImpl implements ChatRepository {
  final ApiService _apiService;

  ChatRepositoryImpl({required ApiService apiService}) : _apiService = apiService;

  @override
  Future<String> createChat({
    required String currentUserId,
    required String otherUserId,
    required String carId,
    required String carTitle,
    required String carImageUrl,
    required double carPrice,
  }) async {
    try {
      final response = await _apiService.post(
        '/api/chats',
        data: {
          'otherUserId': otherUserId,
          'carId': carId,
          'carTitle': carTitle,
          'carImageUrl': carImageUrl,
          'carPrice': carPrice,
        },
      );
      return response.data['id'] as String;
    } on DioException catch (e) {
      throw Exception('Ошибка при создании чата: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  @override
  Future<ChatModel?> getChat(String chatId) async {
    try {
      final response = await _apiService.get('/api/chats/$chatId');
      return ChatModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw Exception('Ошибка при получении чата: ${e.message}');
    }
  }

  @override
  Future<List<ChatModel>> getUserChats(String userId) async {
    try {
      final response = await _apiService.get('/api/chats');
      final data = response.data as List;
      return data.map((item) => _chatFromApiResponse(item as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      debugPrint('Get user chats error: $e');
      return [];
    }
  }

  ChatModel _chatFromApiResponse(Map<String, dynamic> data) {
    final participants = <String, ParticipantInfo>{};
    final participantList = data['participants'] as List? ?? [];
    final participantIds = <String>[];
    
    for (final p in participantList) {
      final pm = p as Map<String, dynamic>;
      final id = pm['id'] as String;
      participantIds.add(id);
      participants[id] = ParticipantInfo(
        id: id,
        name: pm['name'] ?? 'User',
        avatarUrl: pm['photoUrl'],
        phoneNumber: null,
        isOnline: false,
        lastSeen: DateTime.now(),
      );
    }

    return ChatModel(
      id: data['id'] ?? '',
      participantIds: participantIds,
      participants: participants,
      carId: data['carId'],
      carTitle: data['carTitle'],
      carImageUrl: data['carImageUrl'],
      carPrice: (data['carPrice'] as num?)?.toDouble() ?? 0.0,
      lastMessage: data['lastMessage'],
      lastMessageTime: data['lastMessageTime'] != null 
          ? DateTime.tryParse(data['lastMessageTime']) 
          : null,
      lastMessageSenderId: data['lastMessageSenderId'],
      unreadCount: {'default': data['unreadCount'] ?? 0},
      isActive: true,
      createdAt: DateTime.tryParse(data['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<ChatModel?> getChatBetweenUsers(String userId1, String userId2, String carId) async {
    // This would require a specific API endpoint
    return null;
  }

  @override
  Future<void> updateChat(String chatId, Map<String, dynamic> data) async {
    try {
      await _apiService.patch('/api/chats/$chatId', data: data);
    } on DioException catch (e) {
      throw Exception('Ошибка при обновлении чата: ${e.message}');
    }
  }

  @override
  Future<void> deleteChat(String chatId) async {
    try {
      await _apiService.delete('/api/chats/$chatId');
    } on DioException catch (e) {
      throw Exception('Ошибка при удалении чата: ${e.message}');
    }
  }

  @override
  Future<void> markChatAsRead(String chatId, String userId) async {
    // Messages are marked as read when fetched
  }

  @override
  Future<void> updateTypingStatus(String chatId, String userId, bool isTyping) async {
    // Not implemented for REST API
  }

  @override
  Future<void> updateLastSeen(String chatId, String userId) async {
    // Not implemented for REST API
  }

  @override
  Future<String> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    required MessageType type,
    List<String>? imageUrls,
    String? replyToId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _apiService.post(
        '/api/chats/$chatId/messages',
        data: {
          'content': content,
          'type': type.name,
          'replyToId': replyToId,
        },
      );
      return response.data['id'] as String;
    } on DioException catch (e) {
      throw Exception('Ошибка при отправке сообщения: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  @override
  Future<List<MessageModel>> getChatMessages(String chatId, {int limit = 50, String? lastMessageId}) async {
    try {
      final response = await _apiService.get(
        '/api/chats/$chatId/messages',
        queryParameters: {'limit': limit},
      );
      final data = response.data as List;
      return data.map((item) => _messageFromApiResponse(item as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      debugPrint('Get chat messages error: $e');
      return [];
    }
  }

  MessageModel _messageFromApiResponse(Map<String, dynamic> data) {
    return MessageModel(
      id: data['id'] ?? '',
      chatId: data['chatId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? 'User',
      senderAvatarUrl: data['senderPhotoUrl'],
      content: data['content'] ?? '',
      type: MessageType.values.firstWhere(
        (t) => t.name == data['type'],
        orElse: () => MessageType.text,
      ),
      status: MessageStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => MessageStatus.sent,
      ),
      createdAt: DateTime.tryParse(data['createdAt'] ?? '') ?? DateTime.now(),
      replyToId: data['replyToId'],
      imageUrls: (data['imageUrls'] as List?)?.cast<String>(),
      readAt: data['readAt'] != null ? DateTime.tryParse(data['readAt']) : null,
    );
  }

  @override
  Future<void> updateMessage(String chatId, String messageId, String newContent) async {
    // Not implemented
  }

  @override
  Future<void> deleteMessage(String chatId, String messageId) async {
    // Not implemented
  }

  @override
  Future<void> markMessageAsRead(String chatId, String messageId, String userId) async {
    // Messages are marked as read when fetched
  }

  @override
  Future<void> markAllMessagesAsRead(String chatId, String userId) async {
    // Messages are marked as read when fetched
  }

  @override
  Stream<List<ChatModel>> watchUserChats(String userId) async* {
    while (true) {
      yield await getUserChats(userId);
      await Future.delayed(const Duration(seconds: 10));
    }
  }

  @override
  Stream<ChatModel?> watchChat(String chatId) async* {
    while (true) {
      yield await getChat(chatId);
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Stream<List<MessageModel>> watchChatMessages(String chatId) async* {
    while (true) {
      yield await getChatMessages(chatId);
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  @override
  Stream<int> watchUnreadCount(String userId) async* {
    await for (final chats in watchUserChats(userId)) {
      int total = 0;
      for (final chat in chats) {
        total += chat.getUnreadCount(userId);
      }
      yield total;
    }
  }
}
