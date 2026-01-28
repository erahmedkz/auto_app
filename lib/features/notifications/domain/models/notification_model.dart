import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
class NotificationModel with _$NotificationModel {
  const NotificationModel._();

  const factory NotificationModel({
    required String id,
    required String userId,
    required String title,
    required String body,
    required NotificationType type,
    required bool isRead,
    required DateTime createdAt,
    DateTime? readAt,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? actionUrl,
    String? senderId,
    String? senderName,
    String? senderAvatarUrl,
    String? carId,
    String? carTitle,
    String? carImageUrl,
    String? chatId,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  String getIcon() {
    switch (type) {
      case NotificationType.message:
        return '💬';
      case NotificationType.favorite:
        return '❤️';
      case NotificationType.priceChange:
        return '💰';
      case NotificationType.newListing:
        return '📢';
      case NotificationType.system:
        return '📣';
      case NotificationType.promotion:
        return '🎉';
      case NotificationType.reminder:
        return '⏰';
      case NotificationType.review:
        return '⭐';
    }
  }

  String getFormattedTime() {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 365) {
      return '${difference.inDays ~/ 365} г. назад';
    } else if (difference.inDays > 30) {
      return '${difference.inDays ~/ 30} мес. назад';
    } else if (difference.inDays > 0) {
      if (difference.inDays == 1) {
        return 'Вчера';
      }
      return '${difference.inDays} дн. назад';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ч. назад';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} мин. назад';
    } else {
      return 'Только что';
    }
  }

  String getActionText() {
    switch (type) {
      case NotificationType.message:
        return 'Открыть чат';
      case NotificationType.favorite:
        return 'Посмотреть';
      case NotificationType.priceChange:
        return 'Посмотреть объявление';
      case NotificationType.newListing:
        return 'Посмотреть объявление';
      case NotificationType.system:
        return 'Подробнее';
      case NotificationType.promotion:
        return 'Узнать больше';
      case NotificationType.reminder:
        return 'Открыть';
      case NotificationType.review:
        return 'Посмотреть отзыв';
    }
  }

  bool get hasAction => actionUrl != null || chatId != null || carId != null;

  bool get hasImage => imageUrl != null || carImageUrl != null || senderAvatarUrl != null;

  String? getDisplayImageUrl() {
    return imageUrl ?? carImageUrl ?? senderAvatarUrl;
  }
}

enum NotificationType {
  @JsonValue('message')
  message,
  @JsonValue('favorite')
  favorite,
  @JsonValue('priceChange')
  priceChange,
  @JsonValue('newListing')
  newListing,
  @JsonValue('system')
  system,
  @JsonValue('promotion')
  promotion,
  @JsonValue('reminder')
  reminder,
  @JsonValue('review')
  review,
}
