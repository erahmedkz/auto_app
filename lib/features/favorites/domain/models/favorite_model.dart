import 'package:freezed_annotation/freezed_annotation.dart';

part 'favorite_model.freezed.dart';
part 'favorite_model.g.dart';

@freezed
class FavoriteModel with _$FavoriteModel {
  const FavoriteModel._();

  // ignore: invalid_annotation_target
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory FavoriteModel({
    required String id,
    required String userId,
    required String carId,
    required DateTime createdAt,
    // Denormalized car data for quick access
    String? carBrand,
    String? carModel,
    int? carYear,
    double? carPrice,
    String? carImageUrl,
    String? carLocation,
    int? carMileage,
  }) = _FavoriteModel;

  factory FavoriteModel.fromJson(Map<String, dynamic> json) => 
      _$FavoriteModelFromJson(json);

  String get carFullName => '${carBrand ?? ''} ${carModel ?? ''}'.trim();

  String get formattedPrice {
    if (carPrice == null) return '';
    if (carPrice! >= 1000000) {
      return '${(carPrice! / 1000000).toStringAsFixed(1)}M ₸';
    } else if (carPrice! >= 1000) {
      return '${(carPrice! / 1000).toStringAsFixed(0)}K ₸';
    }
    return '${carPrice!.toStringAsFixed(0)} ₸';
  }

  String get formattedMileage {
    if (carMileage == null) return '';
    if (carMileage! >= 1000) {
      return '${(carMileage! / 1000).toStringAsFixed(0)} тыс. км';
    }
    return '$carMileage км';
  }

  String getFormattedDate() {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 365) {
      return '${difference.inDays ~/ 365} г. назад';
    } else if (difference.inDays > 30) {
      return '${difference.inDays ~/ 30} мес. назад';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} дн. назад';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ч. назад';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} мин. назад';
    } else {
      return 'только что';
    }
  }
}
