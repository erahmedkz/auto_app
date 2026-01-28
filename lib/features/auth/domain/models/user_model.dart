/// User Model - Модель пользователя
/// Кастомный fromJson для обработки данных от нашего backend

class UserModel {
  final String id;
  final String email;
  final String name;
  final String? surname;
  final String? phone;
  final String? photoUrl;
  final bool isVerified;
  final bool isDealer;
  final int totalAds;
  final int activeAds;
  final int soldCars;
  final double rating;
  final int reviewsCount;
  final List<String> favoriteCarIds;
  final List<String> savedSearches;
  final String? bio;
  final String? city;
  final String? address;
  final DateTime? birthDate;
  final String languageCode;
  final String theme;
  final bool notificationsEnabled;
  final bool emailNotifications;
  final bool smsNotifications;
  final bool biometricEnabled;
  final DateTime? lastSeen;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic> metadata;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.surname,
    this.phone,
    this.photoUrl,
    this.isVerified = false,
    this.isDealer = false,
    this.totalAds = 0,
    this.activeAds = 0,
    this.soldCars = 0,
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.favoriteCarIds = const [],
    this.savedSearches = const [],
    this.bio,
    this.city,
    this.address,
    this.birthDate,
    this.languageCode = 'ru',
    this.theme = 'dark',
    this.notificationsEnabled = true,
    this.emailNotifications = true,
    this.smsNotifications = false,
    this.biometricEnabled = false,
    this.lastSeen,
    this.createdAt,
    this.updatedAt,
    this.metadata = const {},
  });

  /// Custom fromJson that handles both camelCase (from login) and snake_case (from /me)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Handle id as either int or string
    final idValue = json['id'];
    final id = idValue is int ? idValue.toString() : (idValue?.toString() ?? '');
    
    // Handle email
    final email = json['email']?.toString() ?? '';
    
    // Handle name
    final name = json['name']?.toString() ?? '';
    
    // Handle surname (snake_case)
    final surname = json['surname']?.toString();
    
    // Handle phone
    final phone = json['phone']?.toString();
    
    // Handle photoUrl (both camelCase and snake_case)
    final photoUrl = json['photoUrl']?.toString() ?? json['photo_url']?.toString();
    
    // Handle isVerified (both camelCase and snake_case)
    final isVerified = json['isVerified'] as bool? ?? json['is_verified'] as bool? ?? false;
    
    // Handle isDealer (both camelCase and snake_case)
    final isDealer = json['isDealer'] as bool? ?? json['is_dealer'] as bool? ?? false;
    
    // Handle numeric fields with snake_case
    final totalAds = (json['totalAds'] as num?)?.toInt() ?? (json['total_ads'] as num?)?.toInt() ?? 0;
    final activeAds = (json['activeAds'] as num?)?.toInt() ?? (json['active_ads'] as num?)?.toInt() ?? 0;
    final soldCars = (json['soldCars'] as num?)?.toInt() ?? (json['sold_cars'] as num?)?.toInt() ?? 0;
    final rating = (json['rating'] as num?)?.toDouble() ?? 0.0;
    final reviewsCount = (json['reviewsCount'] as num?)?.toInt() ?? (json['reviews_count'] as num?)?.toInt() ?? 0;
    
    // Handle lists
    final favoriteCarIds = (json['favorite_car_ids'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList() ?? const [];
    final savedSearches = (json['saved_searches'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList() ?? const [];
    
    // Handle optional strings
    final bio = json['bio']?.toString();
    final city = json['city']?.toString();
    final address = json['address']?.toString();
    
    // Handle dates
    DateTime? birthDate;
    if (json['birth_date'] != null) {
      birthDate = DateTime.tryParse(json['birth_date'].toString());
    }
    
    final languageCode = json['languageCode']?.toString() ?? json['language_code']?.toString() ?? 'ru';
    final theme = json['theme']?.toString() ?? 'dark';
    
    final notificationsEnabled = json['notifications_enabled'] as bool? ?? true;
    final emailNotifications = json['email_notifications'] as bool? ?? true;
    final smsNotifications = json['sms_notifications'] as bool? ?? false;
    final biometricEnabled = json['biometric_enabled'] as bool? ?? false;
    
    DateTime? lastSeen;
    if (json['lastSeen'] != null) {
      lastSeen = DateTime.tryParse(json['lastSeen'].toString());
    } else if (json['last_seen'] != null) {
      lastSeen = DateTime.tryParse(json['last_seen'].toString());
    }
    
    DateTime? createdAt;
    if (json['createdAt'] != null) {
      createdAt = DateTime.tryParse(json['createdAt'].toString());
    } else if (json['created_at'] != null) {
      createdAt = DateTime.tryParse(json['created_at'].toString());
    }
    
    DateTime? updatedAt;
    if (json['updatedAt'] != null) {
      updatedAt = DateTime.tryParse(json['updatedAt'].toString());
    } else if (json['updated_at'] != null) {
      updatedAt = DateTime.tryParse(json['updated_at'].toString());
    }
    
    final metadata = json['metadata'] as Map<String, dynamic>? ?? const {};
    
    return UserModel(
      id: id,
      email: email,
      name: name,
      surname: surname,
      phone: phone,
      photoUrl: photoUrl,
      isVerified: isVerified,
      isDealer: isDealer,
      totalAds: totalAds,
      activeAds: activeAds,
      soldCars: soldCars,
      rating: rating,
      reviewsCount: reviewsCount,
      favoriteCarIds: favoriteCarIds,
      savedSearches: savedSearches,
      bio: bio,
      city: city,
      address: address,
      birthDate: birthDate,
      languageCode: languageCode,
      theme: theme,
      notificationsEnabled: notificationsEnabled,
      emailNotifications: emailNotifications,
      smsNotifications: smsNotifications,
      biometricEnabled: biometricEnabled,
      lastSeen: lastSeen,
      createdAt: createdAt,
      updatedAt: updatedAt,
      metadata: metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'surname': surname,
      'phone': phone,
      'photo_url': photoUrl,
      'is_verified': isVerified,
      'is_dealer': isDealer,
      'total_ads': totalAds,
      'active_ads': activeAds,
      'sold_cars': soldCars,
      'rating': rating,
      'reviews_count': reviewsCount,
      'favorite_car_ids': favoriteCarIds,
      'saved_searches': savedSearches,
      'bio': bio,
      'city': city,
      'address': address,
      'birth_date': birthDate?.toIso8601String(),
      'language_code': languageCode,
      'theme': theme,
      'notifications_enabled': notificationsEnabled,
      'email_notifications': emailNotifications,
      'sms_notifications': smsNotifications,
      'biometric_enabled': biometricEnabled,
      'last_seen': lastSeen?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'metadata': metadata,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? surname,
    String? phone,
    String? photoUrl,
    bool? isVerified,
    bool? isDealer,
    int? totalAds,
    int? activeAds,
    int? soldCars,
    double? rating,
    int? reviewsCount,
    List<String>? favoriteCarIds,
    List<String>? savedSearches,
    String? bio,
    String? city,
    String? address,
    DateTime? birthDate,
    String? languageCode,
    String? theme,
    bool? notificationsEnabled,
    bool? emailNotifications,
    bool? smsNotifications,
    bool? biometricEnabled,
    DateTime? lastSeen,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      surname: surname ?? this.surname,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      isVerified: isVerified ?? this.isVerified,
      isDealer: isDealer ?? this.isDealer,
      totalAds: totalAds ?? this.totalAds,
      activeAds: activeAds ?? this.activeAds,
      soldCars: soldCars ?? this.soldCars,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      favoriteCarIds: favoriteCarIds ?? this.favoriteCarIds,
      savedSearches: savedSearches ?? this.savedSearches,
      bio: bio ?? this.bio,
      city: city ?? this.city,
      address: address ?? this.address,
      birthDate: birthDate ?? this.birthDate,
      languageCode: languageCode ?? this.languageCode,
      theme: theme ?? this.theme,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      lastSeen: lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

extension UserModelX on UserModel {
  String get fullName => surname != null ? '$name $surname' : name;
  
  String get initials {
    final nameParts = fullName.split(' ');
    if (nameParts.length >= 2 && nameParts[0].isNotEmpty && nameParts[1].isNotEmpty) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'U';
  }
  
  bool get hasProfilePhoto => photoUrl != null && photoUrl!.isNotEmpty;
  
  bool get isOnline {
    if (lastSeen == null) return false;
    final difference = DateTime.now().difference(lastSeen!);
    return difference.inMinutes < 5;
  }
  
  String get memberSince {
    if (createdAt == null) return 'Новый пользователь';
    final months = DateTime.now().difference(createdAt!).inDays ~/ 30;
    if (months < 1) return 'Новый пользователь';
    if (months < 12) return '$months мес.';
    final years = months ~/ 12;
    return '$years г.';
  }
  
  double get responseRate => 0.95;
  
  String get responseTime => '< 1 час';
}
