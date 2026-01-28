import 'package:freezed_annotation/freezed_annotation.dart';

part 'message_model.freezed.dart';
part 'message_model.g.dart';

@freezed
class MessageModel with _$MessageModel {
  const MessageModel._();

  // ignore: invalid_annotation_target
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MessageModel({
    required String id,
    required String chatId,
    required String senderId,
    required String senderName,
    String? senderAvatarUrl,
    required String content,
    required MessageType type,
    required MessageStatus status,
    required DateTime createdAt,
    DateTime? editedAt,
    DateTime? deletedAt,
    DateTime? readAt,
    String? replyToId,
    List<String>? imageUrls,
    Map<String, dynamic>? metadata,
    @Default([]) List<String> readBy,
  }) = _MessageModel;

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  bool get isEdited => editedAt != null;
  bool get isDeleted => deletedAt != null;
  bool get isRead => readAt != null || readBy.isNotEmpty;
  bool get hasReply => replyToId != null;
  bool get hasImages => imageUrls != null && imageUrls!.isNotEmpty;

  bool isReadBy(String userId) => readBy.contains(userId);

  String getFormattedTime() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(createdAt.year, createdAt.month, createdAt.day);

    if (messageDate == today) {
      return '${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
    } else if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Вчера ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
    } else if (now.difference(createdAt).inDays < 7) {
      const weekDays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
      return '${weekDays[createdAt.weekday - 1]} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
    } else {
      return '${createdAt.day.toString().padLeft(2, '0')}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.year}';
    }
  }

  String getStatusIcon() {
    switch (status) {
      case MessageStatus.sending:
        return '⏱';
      case MessageStatus.sent:
        return '✓';
      case MessageStatus.delivered:
        return '✓✓';
      case MessageStatus.read:
        return '✓✓';
      case MessageStatus.failed:
        return '⚠';
    }
  }

  String getDisplayContent() {
    if (isDeleted) return '🚫 Сообщение удалено';

    switch (type) {
      case MessageType.text:
        return content;
      case MessageType.image:
        final count = imageUrls?.length ?? 0;
        return '📷 Фото ($count)';
      case MessageType.location:
        return '📍 Местоположение';
      case MessageType.contact:
        return '👤 Контакт';
      case MessageType.carInfo:
        return '🚗 Информация об автомобиле';
      case MessageType.system:
        return content;
    }
  }
}

enum MessageType {
  @JsonValue('text')
  text,
  @JsonValue('image')
  image,
  @JsonValue('location')
  location,
  @JsonValue('contact')
  contact,
  @JsonValue('carInfo')
  carInfo,
  @JsonValue('system')
  system,
}

enum MessageStatus {
  @JsonValue('sending')
  sending,
  @JsonValue('sent')
  sent,
  @JsonValue('delivered')
  delivered,
  @JsonValue('read')
  read,
  @JsonValue('failed')
  failed,
}
