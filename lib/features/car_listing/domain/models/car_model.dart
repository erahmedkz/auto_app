import 'package:intl/intl.dart';

/// CarModel - Модель автомобиля с безопасным парсингом JSON
/// Обрабатывает null значения и разные форматы полей от backend
class CarModel {
  final String id;
  final String userId;
  final String brand;
  final String model;
  final int year;
  final double price;
  final int mileage;
  final double engineVolume;
  final String transmission;
  final String bodyType;
  final String fuelType;
  final String driveType;
  final String color;
  final String condition;
  final String description;
  final String location;
  final String city;
  final String phoneNumber;
  final List<String> imageUrls;
  final String mainImageUrl;
  final bool isActive;
  final bool isFeatured;
  final int viewsCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? vin;
  final String? plateNumber;
  final int? owners;
  final bool? hasAccident;
  final bool? isExchangePossible;
  final bool? isCreditPossible;
  final Map<String, dynamic>? features;
  final Map<String, dynamic>? technicalInspection;
  final List<String> favoritedBy;

  const CarModel({
    required this.id,
    required this.userId,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    required this.mileage,
    required this.engineVolume,
    required this.transmission,
    required this.bodyType,
    required this.fuelType,
    required this.driveType,
    required this.color,
    required this.condition,
    required this.description,
    required this.location,
    required this.city,
    required this.phoneNumber,
    required this.imageUrls,
    required this.mainImageUrl,
    required this.isActive,
    required this.isFeatured,
    required this.viewsCount,
    required this.createdAt,
    required this.updatedAt,
    this.vin,
    this.plateNumber,
    this.owners,
    this.hasAccident,
    this.isExchangePossible,
    this.isCreditPossible,
    this.features,
    this.technicalInspection,
    this.favoritedBy = const [],
  });

  /// Безопасный парсинг из JSON с обработкой null и разных форматов
  factory CarModel.fromJson(Map<String, dynamic> json) {
    // Helper для безопасного получения строки
    String getString(dynamic value, String defaultValue) {
      if (value == null) return defaultValue;
      return value.toString();
    }

    // Helper для безопасного получения числа
    int getInt(dynamic value, int defaultValue) {
      if (value == null) return defaultValue;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    double getDouble(dynamic value, double defaultValue) {
      if (value == null) return defaultValue;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    bool getBool(dynamic value, bool defaultValue) {
      if (value == null) return defaultValue;
      if (value is bool) return value;
      if (value is String) return value.toLowerCase() == 'true';
      if (value is int) return value != 0;
      return defaultValue;
    }

    DateTime getDateTime(dynamic value, DateTime defaultValue) {
      if (value == null) return defaultValue;
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? defaultValue;
      }
      return defaultValue;
    }

    List<String> getStringList(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList();
      }
      return [];
    }

    // Парсинг с поддержкой snake_case и camelCase
    final id = getString(json['id'], '');
    final userId = getString(json['user_id'] ?? json['userId'], '');
    final brand = getString(json['brand'], 'Unknown');
    final model = getString(json['model'], 'Unknown');
    final year = getInt(json['year'], DateTime.now().year);
    final price = getDouble(json['price'], 0);
    final mileage = getInt(json['mileage'], 0);
    final engineVolume = getDouble(json['engine_volume'] ?? json['engineVolume'], 0);
    final transmission = getString(json['transmission'], 'automatic');
    final bodyType = getString(json['body_type'] ?? json['bodyType'], 'sedan');
    final fuelType = getString(json['fuel_type'] ?? json['fuelType'], 'petrol');
    final driveType = getString(json['drive_type'] ?? json['driveType'], 'fwd');
    final color = getString(json['color'], 'Не указан');
    final condition = getString(json['condition'], 'used');
    final description = getString(json['description'], '');
    final location = getString(json['location'], '');
    final city = getString(json['city'], 'Не указан');
    final phoneNumber = getString(json['phone_number'] ?? json['phoneNumber'], '');
    
    var imageUrls = getStringList(json['image_urls'] ?? json['imageUrls']);
    final mainImageUrl = getString(
      json['main_image_url'] ?? json['mainImageUrl'], 
      imageUrls.isNotEmpty ? imageUrls.first : 'https://via.placeholder.com/400x300?text=No+Image'
    );
    
    // Если imageUrls пустой, добавим mainImageUrl
    if (imageUrls.isEmpty && mainImageUrl.isNotEmpty) {
      imageUrls = [mainImageUrl];
    }
    
    final isActive = getBool(json['is_active'] ?? json['isActive'], true);
    final isFeatured = getBool(json['is_featured'] ?? json['isFeatured'], false);
    final viewsCount = getInt(json['views_count'] ?? json['viewsCount'], 0);
    final now = DateTime.now();
    final createdAt = getDateTime(json['created_at'] ?? json['createdAt'], now);
    final updatedAt = getDateTime(json['updated_at'] ?? json['updatedAt'], now);
    
    return CarModel(
      id: id,
      userId: userId,
      brand: brand,
      model: model,
      year: year,
      price: price,
      mileage: mileage,
      engineVolume: engineVolume,
      transmission: transmission,
      bodyType: bodyType,
      fuelType: fuelType,
      driveType: driveType,
      color: color,
      condition: condition,
      description: description,
      location: location,
      city: city,
      phoneNumber: phoneNumber,
      imageUrls: imageUrls,
      mainImageUrl: mainImageUrl,
      isActive: isActive,
      isFeatured: isFeatured,
      viewsCount: viewsCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      vin: json['vin'] as String?,
      plateNumber: json['plate_number'] ?? json['plateNumber'] as String?,
      owners: json['owners'] as int?,
      hasAccident: json['has_accident'] ?? json['hasAccident'] as bool?,
      isExchangePossible: json['is_exchange_possible'] ?? json['isExchangePossible'] as bool?,
      isCreditPossible: json['is_credit_possible'] ?? json['isCreditPossible'] as bool?,
      features: json['features'] as Map<String, dynamic>?,
      technicalInspection: json['technical_inspection'] ?? json['technicalInspection'] as Map<String, dynamic>?,
      favoritedBy: getStringList(json['favorited_by'] ?? json['favoritedBy']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'brand': brand,
      'model': model,
      'year': year,
      'price': price,
      'mileage': mileage,
      'engine_volume': engineVolume,
      'transmission': transmission,
      'body_type': bodyType,
      'fuel_type': fuelType,
      'drive_type': driveType,
      'color': color,
      'condition': condition,
      'description': description,
      'location': location,
      'city': city,
      'phone_number': phoneNumber,
      'image_urls': imageUrls,
      'main_image_url': mainImageUrl,
      'is_active': isActive,
      'is_featured': isFeatured,
      'views_count': viewsCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'vin': vin,
      'plate_number': plateNumber,
      'owners': owners,
      'has_accident': hasAccident,
      'is_exchange_possible': isExchangePossible,
      'is_credit_possible': isCreditPossible,
      'features': features,
      'technical_inspection': technicalInspection,
      'favorited_by': favoritedBy,
    };
  }

  CarModel copyWith({
    String? id,
    String? userId,
    String? brand,
    String? model,
    int? year,
    double? price,
    int? mileage,
    double? engineVolume,
    String? transmission,
    String? bodyType,
    String? fuelType,
    String? driveType,
    String? color,
    String? condition,
    String? description,
    String? location,
    String? city,
    String? phoneNumber,
    List<String>? imageUrls,
    String? mainImageUrl,
    bool? isActive,
    bool? isFeatured,
    int? viewsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? vin,
    String? plateNumber,
    int? owners,
    bool? hasAccident,
    bool? isExchangePossible,
    bool? isCreditPossible,
    Map<String, dynamic>? features,
    Map<String, dynamic>? technicalInspection,
    List<String>? favoritedBy,
  }) {
    return CarModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      price: price ?? this.price,
      mileage: mileage ?? this.mileage,
      engineVolume: engineVolume ?? this.engineVolume,
      transmission: transmission ?? this.transmission,
      bodyType: bodyType ?? this.bodyType,
      fuelType: fuelType ?? this.fuelType,
      driveType: driveType ?? this.driveType,
      color: color ?? this.color,
      condition: condition ?? this.condition,
      description: description ?? this.description,
      location: location ?? this.location,
      city: city ?? this.city,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      imageUrls: imageUrls ?? this.imageUrls,
      mainImageUrl: mainImageUrl ?? this.mainImageUrl,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      viewsCount: viewsCount ?? this.viewsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      vin: vin ?? this.vin,
      plateNumber: plateNumber ?? this.plateNumber,
      owners: owners ?? this.owners,
      hasAccident: hasAccident ?? this.hasAccident,
      isExchangePossible: isExchangePossible ?? this.isExchangePossible,
      isCreditPossible: isCreditPossible ?? this.isCreditPossible,
      features: features ?? this.features,
      technicalInspection: technicalInspection ?? this.technicalInspection,
      favoritedBy: favoritedBy ?? this.favoritedBy,
    );
  }

  // Computed properties
  String get formattedPrice {
    final formatter = NumberFormat.currency(
      locale: 'ru_RU',
      symbol: '₸',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  String get formattedMileage {
    if (mileage >= 1000) {
      return '${(mileage / 1000).toStringAsFixed(0)} тыс. км';
    }
    return '$mileage км';
  }

  String get yearAndMileage => '$year • $formattedMileage';

  String get engineInfo => '${engineVolume}L • $fuelType';

  String get fullName => '$brand $model';

  bool get isNew => condition == 'new';

  bool get hasImages => imageUrls.isNotEmpty;

  int get imageCount => imageUrls.length;

  String getTransmissionLabel() {
    switch (transmission) {
      case 'manual':
        return 'Механика';
      case 'automatic':
        return 'Автомат';
      case 'cvt':
        return 'Вариатор';
      case 'robot':
        return 'Робот';
      default:
        return transmission;
    }
  }

  String getBodyTypeLabel() {
    switch (bodyType) {
      case 'sedan':
        return 'Седан';
      case 'suv':
        return 'Внедорожник';
      case 'hatchback':
        return 'Хэтчбек';
      case 'coupe':
        return 'Купе';
      case 'minivan':
        return 'Минивэн';
      case 'pickup':
        return 'Пикап';
      case 'universal':
        return 'Универсал';
      default:
        return bodyType;
    }
  }

  String getFuelTypeLabel() {
    switch (fuelType) {
      case 'petrol':
        return 'Бензин';
      case 'diesel':
        return 'Дизель';
      case 'electric':
        return 'Электро';
      case 'hybrid':
        return 'Гибрид';
      case 'gas':
        return 'Газ';
      default:
        return fuelType;
    }
  }

  String getDriveTypeLabel() {
    switch (driveType) {
      case 'fwd':
        return 'Передний';
      case 'rwd':
        return 'Задний';
      case 'awd':
        return 'Полный';
      default:
        return driveType;
    }
  }

  String getConditionLabel() {
    switch (condition) {
      case 'new':
        return 'Новый';
      case 'used':
        return 'Б/У';
      case 'damaged':
        return 'Битый';
      default:
        return condition;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CarModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'CarModel(id: $id, brand: $brand, model: $model)';
}
