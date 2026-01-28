import 'package:intl/intl.dart';

import '../../features/car_listing/domain/models/car_model.dart';
import '../../features/search/domain/models/saved_search.dart';
import '../../features/search/domain/models/search_filters.dart';

/// Демонстрационные данные, которые используются если backend
/// недоступен или ещё не заполнен.
class DemoData {
  DemoData._();

  static final DateFormat _dateFormat = DateFormat('yyyy-MM-ddTHH:mm:ssZ');

  static final List<Map<String, dynamic>> _carJson = [
    {
      'id': 'demo-toyota-camry',
      'user_id': 'demo-seller-1',
      'brand': 'Toyota',
      'model': 'Camry 2.5',
      'year': 2021,
      'price': 12500000,
      'mileage': 42000,
      'engine_volume': 2.5,
      'transmission': 'automatic',
      'body_type': 'sedan',
      'fuel_type': 'petrol',
      'drive_type': 'fwd',
      'color': 'Белый перламутр',
      'condition': 'used',
      'description':
          'Официальный дилерский автомобиль, своевременное ТО, без ДТП. Полный комплект ключей и сервисная книга.',
      'location': 'Алматы, пр. Аль-Фараби',
      'city': 'Алматы',
      'phone_number': '+7 700 555 44 11',
      'image_urls': [
        'https://images.unsplash.com/photo-1621007806512-be7837461c57?auto=format&fit=crop&w=1600&q=80',
        'https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=1600&q=80',
      ],
      'main_image_url':
          'https://images.unsplash.com/photo-1621007806512-be7837461c57?auto=format&fit=crop&w=1600&q=80',
      'is_active': true,
      'is_featured': true,
      'views_count': 1324,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 2))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'vin': 'JTNB13HK603514236',
      'plate_number': 'KZ 777 AAA',
      'owners': 1,
      'has_accident': false,
      'is_exchange_possible': false,
      'is_credit_possible': true,
      'features': {
        'parking_assist': true,
        'heated_seats': true,
        'panorama_roof': false,
      },
      'technical_inspection': {
        'status': 'passed',
        'valid_until':
            _dateFormat.format(DateTime.now().add(const Duration(days: 240))),
      },
      'favorited_by': <String>[],
    },
    {
      'id': 'demo-bmw-x5',
      'user_id': 'demo-seller-2',
      'brand': 'BMW',
      'model': 'X5 xDrive30d',
      'year': 2022,
      'price': 32500000,
      'mileage': 18000,
      'engine_volume': 3.0,
      'transmission': 'automatic',
      'body_type': 'suv',
      'fuel_type': 'diesel',
      'drive_type': 'awd',
      'color': 'Серый графит',
      'condition': 'used',
      'description':
          'Максимальная комплектация M Sport. Салон кожа Merino, лазерная оптика, пакет Driving Assistant Professional.',
      'location': 'Астана, ул. Туран',
      'city': 'Астана',
      'phone_number': '+7 701 777 09 90',
      'image_urls': [
        'https://images.unsplash.com/photo-1549399500-1448883e708b?auto=format&fit=crop&w=1600&q=80',
        'https://images.unsplash.com/photo-1617531653332-bd46c24f2068?auto=format&fit=crop&w=1600&q=80',
      ],
      'main_image_url':
          'https://images.unsplash.com/photo-1549399500-1448883e708b?auto=format&fit=crop&w=1600&q=80',
      'is_active': true,
      'is_featured': true,
      'views_count': 2210,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 4))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'vin': 'WBAXH24080D114578',
      'plate_number': 'KZ 020 KZ',
      'owners': 1,
      'has_accident': false,
      'is_exchange_possible': true,
      'is_credit_possible': true,
      'features': {
        'm_package': true,
        'air_suspension': true,
        'heads_up_display': true,
      },
      'technical_inspection': {
        'status': 'passed',
        'valid_until':
            _dateFormat.format(DateTime.now().add(const Duration(days: 300))),
      },
      'favorited_by': <String>[],
    },
    {
      'id': 'demo-tesla-model3',
      'user_id': 'demo-seller-3',
      'brand': 'Tesla',
      'model': 'Model 3 Long Range',
      'year': 2023,
      'price': 29800000,
      'mileage': 9000,
      'engine_volume': 0.0,
      'transmission': 'automatic',
      'body_type': 'sedan',
      'fuel_type': 'electric',
      'drive_type': 'awd',
      'color': 'Синий металлик',
      'condition': 'new',
      'description':
          'Официальная поставка, гарантия 4 года или 80 000 км. Установлены зимние шины, полный комплект ключей.',
      'location': 'Алматы, ТРЦ Dostyk Plaza',
      'city': 'Алматы',
      'phone_number': '+7 778 003 33 22',
      'image_urls': [
        'https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&w=1600&q=80',
        'https://images.unsplash.com/photo-1536700503339-1e4b06520771?auto=format&fit=crop&w=1600&q=80',
      ],
      'main_image_url':
          'https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&w=1600&q=80',
      'is_active': true,
      'is_featured': true,
      'views_count': 980,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'vin': '5YJ3E1EA7LF678345',
      'plate_number': 'KZ EV 505',
      'owners': 0,
      'has_accident': false,
      'is_exchange_possible': false,
      'is_credit_possible': true,
      'features': {
        'autopilot': true,
        'heated_seats': true,
        'premium_audio': true,
      },
      'technical_inspection': {
        'status': 'passed',
        'valid_until':
            _dateFormat.format(DateTime.now().add(const Duration(days: 360))),
      },
      'favorited_by': <String>[],
    },
    {
      'id': 'demo-lexus-rx350',
      'user_id': 'demo-seller-4',
      'brand': 'Lexus',
      'model': 'RX 350 Signature',
      'year': 2020,
      'price': 26500000,
      'mileage': 52000,
      'engine_volume': 3.5,
      'transmission': 'automatic',
      'body_type': 'suv',
      'fuel_type': 'petrol',
      'drive_type': 'awd',
      'color': 'Чёрный оникс',
      'condition': 'used',
      'description':
          'Автомобиль обслужен у официального дилера, без ДТП, салон — кожа цвет слоновая кость. Установлен Webasto.',
      'location': 'Астана, пр. Кабанбай батыра',
      'city': 'Астана',
      'phone_number': '+7 775 455 77 33',
      'image_urls': [
        'https://images.unsplash.com/photo-1519750157634-b6d493a0f77c?auto=format&fit=crop&w=1600&q=80',
        'https://images.unsplash.com/photo-1623869675781-80aa31012a5a?auto=format&fit=crop&w=1600&q=80',
      ],
      'main_image_url':
          'https://images.unsplash.com/photo-1519750157634-b6d493a0f77c?auto=format&fit=crop&w=1600&q=80',
      'is_active': true,
      'is_featured': false,
      'views_count': 1640,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 6))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'vin': 'JTJBM7FX3L5247632',
      'plate_number': 'KZ 505 LEX',
      'owners': 1,
      'has_accident': false,
      'is_exchange_possible': true,
      'is_credit_possible': true,
      'features': {
        'mark_levinson_audio': true,
        'ventilated_seats': true,
        '360_camera': true,
      },
      'technical_inspection': {
        'status': 'passed',
        'valid_until':
            _dateFormat.format(DateTime.now().add(const Duration(days: 180))),
      },
      'favorited_by': <String>[],
    },
    {
      'id': 'demo-hyundai-solaris',
      'user_id': 'demo-seller-5',
      'brand': 'Hyundai',
      'model': 'Solaris Comfort',
      'year': 2019,
      'price': 6300000,
      'mileage': 68000,
      'engine_volume': 1.6,
      'transmission': 'automatic',
      'body_type': 'sedan',
      'fuel_type': 'petrol',
      'drive_type': 'fwd',
      'color': 'Синий океан',
      'condition': 'used',
      'description':
          'Отличный городской автомобиль. Один владелец, сервисная история на руках. Комплект зимней резины в подарок.',
      'location': 'Шымкент, ул. Рыскулова',
      'city': 'Шымкент',
      'phone_number': '+7 702 211 88 55',
      'image_urls': [
        'https://images.unsplash.com/photo-1629897048514-3dd7d11ca223?auto=format&fit=crop&w=1600&q=80',
        'https://images.unsplash.com/photo-1632038229977-87b45e9a2e16?auto=format&fit=crop&w=1600&q=80',
      ],
      'main_image_url':
          'https://images.unsplash.com/photo-1629897048514-3dd7d11ca223?auto=format&fit=crop&w=1600&q=80',
      'is_active': true,
      'is_featured': false,
      'views_count': 720,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 7))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'vin': 'KMHCT41BDHU765432',
      'plate_number': 'KZ 357 SOL',
      'owners': 1,
      'has_accident': false,
      'is_exchange_possible': false,
      'is_credit_possible': true,
      'features': {
        'android_auto': true,
        'rear_camera': true,
        'heated_wheel': true,
      },
      'technical_inspection': {
        'status': 'passed',
        'valid_until':
            _dateFormat.format(DateTime.now().add(const Duration(days: 120))),
      },
      'favorited_by': <String>[],
    },
    {
      'id': 'demo-mercedes-c200',
      'user_id': 'demo-seller-6',
      'brand': 'Mercedes-Benz',
      'model': 'C200 AMG Line',
      'year': 2022,
      'price': 24900000,
      'mileage': 25000,
      'engine_volume': 2.0,
      'transmission': 'automatic',
      'body_type': 'sedan',
      'fuel_type': 'petrol',
      'drive_type': 'rwd',
      'color': 'Белый бриллиант',
      'condition': 'used',
      'description':
          'Официальный автомобиль, полная история обслуживания. AMG пакет, панорамная крыша, ambient освещение.',
      'location': 'Алматы, пр. Достык',
      'city': 'Алматы',
      'phone_number': '+7 707 999 88 77',
      'image_urls': [
        'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?auto=format&fit=crop&w=1600&q=80',
        'https://images.unsplash.com/photo-1617469767053-d3b523a0b982?auto=format&fit=crop&w=1600&q=80',
      ],
      'main_image_url':
          'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?auto=format&fit=crop&w=1600&q=80',
      'is_active': true,
      'is_featured': true,
      'views_count': 1890,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 3))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'vin': 'WDBRF61J72F234567',
      'plate_number': 'KZ 001 MB',
      'owners': 1,
      'has_accident': false,
      'is_exchange_possible': true,
      'is_credit_possible': true,
      'features': {
        'amg_package': true,
        'ambient_light': true,
        'panorama_roof': true,
      },
      'technical_inspection': {
        'status': 'passed',
        'valid_until':
            _dateFormat.format(DateTime.now().add(const Duration(days: 280))),
      },
      'favorited_by': <String>[],
    },
    {
      'id': 'demo-kia-sportage',
      'user_id': 'demo-seller-7',
      'brand': 'Kia',
      'model': 'Sportage GT-Line',
      'year': 2023,
      'price': 18500000,
      'mileage': 12000,
      'engine_volume': 2.0,
      'transmission': 'automatic',
      'body_type': 'suv',
      'fuel_type': 'petrol',
      'drive_type': 'awd',
      'color': 'Серебристый',
      'condition': 'used',
      'description':
          'Новое поколение Sportage. GT-Line комплектация, полный привод, панорамная крыша. Гарантия до 2028 года.',
      'location': 'Караганда, пр. Бухар жырау',
      'city': 'Караганда',
      'phone_number': '+7 705 333 44 55',
      'image_urls': [
        'https://images.unsplash.com/photo-1609521263047-f8f205293f24?auto=format&fit=crop&w=1600&q=80',
        'https://images.unsplash.com/photo-1606664515524-ed2f786a0bd6?auto=format&fit=crop&w=1600&q=80',
      ],
      'main_image_url':
          'https://images.unsplash.com/photo-1609521263047-f8f205293f24?auto=format&fit=crop&w=1600&q=80',
      'is_active': true,
      'is_featured': false,
      'views_count': 950,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 5))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'vin': 'KNAPH81C4M5876543',
      'plate_number': 'KZ 888 KIA',
      'owners': 1,
      'has_accident': false,
      'is_exchange_possible': false,
      'is_credit_possible': true,
      'features': {
        'heated_steering': true,
        'bose_audio': true,
        'wireless_charging': true,
      },
      'technical_inspection': {
        'status': 'passed',
        'valid_until':
            _dateFormat.format(DateTime.now().add(const Duration(days: 350))),
      },
      'favorited_by': <String>[],
    },
    {
      'id': 'demo-audi-a6',
      'user_id': 'demo-seller-8',
      'brand': 'Audi',
      'model': 'A6 45 TFSI',
      'year': 2021,
      'price': 28700000,
      'mileage': 35000,
      'engine_volume': 2.0,
      'transmission': 'automatic',
      'body_type': 'sedan',
      'fuel_type': 'petrol',
      'drive_type': 'awd',
      'color': 'Чёрный металлик',
      'condition': 'used',
      'description':
          'Premium комплектация, Matrix LED фары, виртуальная панель приборов, адаптивный круиз-контроль.',
      'location': 'Астана, пр. Республики',
      'city': 'Астана',
      'phone_number': '+7 708 111 22 33',
      'image_urls': [
        'https://images.unsplash.com/photo-1603584173870-7f23fdae1b7a?auto=format&fit=crop&w=1600&q=80',
        'https://images.unsplash.com/photo-1606664515524-ed2f786a0bd6?auto=format&fit=crop&w=1600&q=80',
      ],
      'main_image_url':
          'https://images.unsplash.com/photo-1603584173870-7f23fdae1b7a?auto=format&fit=crop&w=1600&q=80',
      'is_active': true,
      'is_featured': true,
      'views_count': 1560,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 8))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'vin': 'WAUZZZ4GXLN123456',
      'plate_number': 'KZ 006 AUDI',
      'owners': 2,
      'has_accident': false,
      'is_exchange_possible': true,
      'is_credit_possible': true,
      'features': {
        'matrix_led': true,
        'virtual_cockpit': true,
        'adaptive_cruise': true,
      },
      'technical_inspection': {
        'status': 'passed',
        'valid_until':
            _dateFormat.format(DateTime.now().add(const Duration(days: 200))),
      },
      'favorited_by': <String>[],
    },
  ];

  static final List<CarModel> _cars =
      _carJson.map(CarModel.fromJson).toList();

  static List<CarModel> recentCars({int limit = 10}) =>
      _cars.take(limit).toList();

  static List<CarModel> featuredCars() =>
      _cars.where((car) => car.isFeatured).toList();

  static CarModel? findCar(String id) {
    try {
      return _cars.firstWhere((car) => car.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<CarModel> searchCars({
    String? query,
    String? brand,
    String? city,
    double? minPrice,
    double? maxPrice,
    int? minYear,
    int? maxYear,
  }) {
    var results = _cars.toList();

    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      results = results.where((car) =>
          car.brand.toLowerCase().contains(q) ||
          car.model.toLowerCase().contains(q) ||
          car.description.toLowerCase().contains(q)).toList();
    }

    if (brand != null && brand.isNotEmpty) {
      results = results.where((car) =>
          car.brand.toLowerCase() == brand.toLowerCase()).toList();
    }

    if (city != null && city.isNotEmpty) {
      results = results.where((car) =>
          car.city.toLowerCase() == city.toLowerCase()).toList();
    }

    if (minPrice != null) {
      results = results.where((car) => car.price >= minPrice).toList();
    }

    if (maxPrice != null) {
      results = results.where((car) => car.price <= maxPrice).toList();
    }

    if (minYear != null) {
      results = results.where((car) => car.year >= minYear).toList();
    }

    if (maxYear != null) {
      results = results.where((car) => car.year <= maxYear).toList();
    }

    return results;
  }

  static final List<Map<String, dynamic>> _savedSearchJson = [
    {
      'id': 'saved-1',
      'user_id': 'demo-user',
      'name': 'Toyota в Алматы',
      'filters': {'brand': 'Toyota', 'city': 'Алматы'},
      'created_at': DateTime.now().subtract(const Duration(days: 10)).toIso8601String(),
    },
    {
      'id': 'saved-2',
      'user_id': 'demo-user',
      'name': 'Внедорожники до 30 млн',
      'filters': {'bodyType': 'suv', 'maxPrice': 30000000},
      'created_at': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
    },
  ];

  static List<SavedSearch> savedSearches([String? userId]) {
    final searchList = userId != null
        ? _savedSearchJson.where((json) => json['user_id'] == userId).toList()
        : _savedSearchJson;
        
    return searchList
        .map((json) => SavedSearch(
              id: json['id'] as String,
              name: json['name'] as String,
              filters: SearchFilters.fromJson(json['filters'] as Map<String, dynamic>),
              createdAt: DateTime.parse(json['created_at'] as String),
            ))
        .toList();
  }
}
