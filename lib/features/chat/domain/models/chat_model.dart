import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_model.freezed.dart';
part 'chat_model.g.dart';

@freezed
class ChatModel with _$ChatModel {
  const ChatModel._();

  // ignore: invalid_annotation_target
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ChatModel({
    required String id,
    required List<String> participantIds,
    required Map<String, ParticipantInfo> participants,
    required String carId,
    required String carTitle,
    required String carImageUrl,
    required double carPrice,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? lastMessageSenderId,
    required Map<String, int> unreadCount,
    required bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default({}) Map<String, DateTime> typing,
    @Default({}) Map<String, DateTime> lastSeen,
  }) = _ChatModel;

  factory ChatModel.fromJson(Map<String, dynamic> json) =>
      _$ChatModelFromJson(json);

  String getOtherParticipantId(String currentUserId) {
    return participantIds.firstWhere((id) => id != currentUserId);
  }

  ParticipantInfo? getOtherParticipant(String currentUserId) {
    final otherId = getOtherParticipantId(currentUserId);
    return participants[otherId];
  }

  bool hasUnreadMessages(String userId) {
    return (unreadCount[userId] ?? 0) > 0;
  }

  int getUnreadCount(String userId) {
    return unreadCount[userId] ?? 0;
  }

  bool isUserTyping(String userId) {
    final typingTime = typing[userId];
    if (typingTime == null) return false;
    return DateTime.now().difference(typingTime).inSeconds < 3;
  }

  bool isUserOnline(String userId) {
    final lastSeenTime = lastSeen[userId];
    if (lastSeenTime == null) return false;
    return DateTime.now().difference(lastSeenTime).inMinutes < 5;
  }

  String getFormattedLastMessageTime() {
    if (lastMessageTime == null) return '';

    final now = DateTime.now();
    final difference = now.difference(lastMessageTime!);

    if (difference.inDays > 365) {
      return '${difference.inDays ~/ 365} г.';
    } else if (difference.inDays > 30) {
      return '${difference.inDays ~/ 30} мес.';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} д.';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ч.';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} мин.';
    } else {
      return 'только что';
    }
  }
}

@freezed
class ParticipantInfo with _$ParticipantInfo {
  const ParticipantInfo._();

  // ignore: invalid_annotation_target
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ParticipantInfo({
    required String id,
    required String name,
    String? avatarUrl,
    String? phoneNumber,
    @Default(false) bool isOnline,
    DateTime? lastSeen,
  }) = _ParticipantInfo;

  factory ParticipantInfo.fromJson(Map<String, dynamic> json) =>
      _$ParticipantInfoFromJson(json);

  String getLastSeenText() {
    if (isOnline) return 'В сети';
    if (lastSeen == null) return 'Не в сети';

    final now = DateTime.now();
    final difference = now.difference(lastSeen!);

    if (difference.inDays > 0) {
      return 'был(а) ${difference.inDays} д. назад';
    } else if (difference.inHours > 0) {
      return 'был(а) ${difference.inHours} ч. назад';
    } else if (difference.inMinutes > 0) {
      return 'был(а) ${difference.inMinutes} мин. назад';
    } else {
      return 'был(а) только что';
    }
  }
}
