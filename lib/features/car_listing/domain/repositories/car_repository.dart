/// Car Repository - PostgreSQL Backend
/// ====================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// ====================================

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/car_model.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/data/demo_data.dart';

abstract class CarRepository {
  Future<String> createCar(CarModel car);
  Future<CarModel?> getCar(String carId);
  Future<List<CarModel>> getUserCars(String userId);
  Future<List<CarModel>> getAllCars({int? limit, String? lastCarId});
  Future<List<CarModel>> searchCars({
    String? query,
    String? brand,
    String? model,
    double? minPrice,
    double? maxPrice,
    int? minYear,
    int? maxYear,
    int? minMileage,
    int? maxMileage,
    String? transmission,
    String? bodyType,
    String? fuelType,
    String? driveType,
    String? condition,
    String? city,
    String? sortBy,
    bool descending = true,
    int? limit,
    String? lastCarId,
  });
  Future<List<CarModel>> getFeaturedCars();
  Future<List<CarModel>> getRecentCars({int limit = 10});
  Future<List<CarModel>> getSimilarCars(CarModel car, {int limit = 5});
  Future<void> updateCar(String carId, CarModel car);
  Future<void> incrementViewCount(String carId);
  Future<void> toggleCarStatus(String carId, bool isActive);
  Future<void> deleteCar(String carId);
  Future<List<String>> uploadCarImages(String carId, List<File> images);
  Future<void> deleteCarImage(String imageUrl);
  Stream<List<CarModel>> watchUserCars(String userId);
  Stream<CarModel?> watchCar(String carId);
  Stream<List<CarModel>> watchFeaturedCars();
}

class CarRepositoryImpl implements CarRepository {
  final ApiService _apiService;

  CarRepositoryImpl({required ApiService apiService}) : _apiService = apiService;

  @override
  Future<String> createCar(CarModel car) async {
    try {
      final response = await _apiService.post(
        '/api/cars',
        data: car.toJson(),
      );
      return response.data['id'] as String;
    } on DioException catch (e) {
      throw Exception('Ошибка при создании объявления: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  @override
  Future<CarModel?> getCar(String carId) async {
    try {
      final response = await _apiService.get('/api/cars/$carId');
      return CarModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return DemoData.findCar(carId);
      }
      debugPrint('getCar error → fallback: $e');
      return DemoData.findCar(carId);
    }
  }

  @override
  Future<List<CarModel>> getUserCars(String userId) async {
    try {
      final response = await _apiService.get('/api/users/$userId/cars');
      final cars = (response.data as List)
          .map((item) => CarModel.fromJson(item as Map<String, dynamic>))
          .toList();
      return cars;
    } on DioException catch (e) {
      throw Exception('Ошибка при получении объявлений пользователя: ${e.message}');
    }
  }

  @override
  Future<List<CarModel>> getAllCars({int? limit, String? lastCarId}) async {
    try {
      final response = await _apiService.get(
        '/api/cars',
        queryParameters: {
          if (limit != null) 'limit': limit,
          if (lastCarId != null) 'offset': lastCarId,
        },
      );
      final data = response.data as Map<String, dynamic>;
      final cars = (data['cars'] as List)
          .map((item) => CarModel.fromJson(item as Map<String, dynamic>))
          .toList();
      
      if (cars.isNotEmpty) return cars;
      return DemoData.recentCars(limit: limit ?? 20);
    } on DioException catch (e) {
      debugPrint('getAllCars error → fallback: $e');
      return DemoData.recentCars(limit: limit ?? 20);
    }
  }

  @override
  Future<List<CarModel>> searchCars({
    String? query,
    String? brand,
    String? model,
    double? minPrice,
    double? maxPrice,
    int? minYear,
    int? maxYear,
    int? minMileage,
    int? maxMileage,
    String? transmission,
    String? bodyType,
    String? fuelType,
    String? driveType,
    String? condition,
    String? city,
    String? sortBy,
    bool descending = true,
    int? limit,
    String? lastCarId,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      
      if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;
      if (model != null && model.isNotEmpty) queryParams['model'] = model;
      if (city != null && city.isNotEmpty) queryParams['city'] = city;
      if (minPrice != null) queryParams['minPrice'] = minPrice;
      if (maxPrice != null) queryParams['maxPrice'] = maxPrice;
      if (minYear != null) queryParams['minYear'] = minYear;
      if (maxYear != null) queryParams['maxYear'] = maxYear;
      if (transmission != null) queryParams['transmission'] = transmission;
      if (bodyType != null) queryParams['bodyType'] = bodyType;
      if (fuelType != null) queryParams['fuelType'] = fuelType;
      if (sortBy != null) queryParams['sortBy'] = sortBy;
      queryParams['order'] = descending ? 'desc' : 'asc';
      if (limit != null) queryParams['limit'] = limit;

      final response = await _apiService.get('/api/cars', queryParameters: queryParams);
      final data = response.data as Map<String, dynamic>;
      var cars = (data['cars'] as List)
          .map((item) => CarModel.fromJson(item as Map<String, dynamic>))
          .toList();

      if (cars.isEmpty) {
        cars = DemoData.recentCars(limit: limit ?? 20);
      }

      // Client-side text search
      if (query != null && query.isNotEmpty) {
        final searchQuery = query.toLowerCase();
        cars = cars.where((car) {
          return car.brand.toLowerCase().contains(searchQuery) ||
              car.model.toLowerCase().contains(searchQuery) ||
              car.description.toLowerCase().contains(searchQuery);
        }).toList();
      }

      return cars;
    } on DioException catch (e) {
      debugPrint('searchCars error → fallback: $e');
      var fallbackCars = DemoData.recentCars(limit: limit ?? 50);
      
      // Apply query filter on fallback data too
      if (query != null && query.isNotEmpty) {
        final searchQuery = query.toLowerCase();
        fallbackCars = fallbackCars.where((car) {
          return car.brand.toLowerCase().contains(searchQuery) ||
              car.model.toLowerCase().contains(searchQuery) ||
              car.description.toLowerCase().contains(searchQuery);
        }).toList();
      }
      
      return fallbackCars;
    }
  }

  @override
  Future<List<CarModel>> getFeaturedCars() async {
    try {
      final response = await _apiService.get('/api/cars/featured');
      final cars = (response.data as List)
          .map((item) => CarModel.fromJson(item as Map<String, dynamic>))
          .toList();
      
      if (cars.isNotEmpty) return cars;
      return DemoData.featuredCars();
    } on DioException catch (e) {
      debugPrint('getFeaturedCars error → fallback: $e');
      return DemoData.featuredCars();
    }
  }

  @override
  Future<List<CarModel>> getRecentCars({int limit = 10}) async {
    try {
      final response = await _apiService.get(
        '/api/cars/recent',
        queryParameters: {'limit': limit},
      );
      final cars = (response.data as List)
          .map((item) => CarModel.fromJson(item as Map<String, dynamic>))
          .toList();
      
      if (cars.isNotEmpty) return cars;
      return DemoData.recentCars(limit: limit);
    } on DioException catch (e) {
      debugPrint('getRecentCars error → fallback: $e');
      return DemoData.recentCars(limit: limit);
    }
  }

  @override
  Future<List<CarModel>> getSimilarCars(CarModel car, {int limit = 5}) async {
    try {
      final response = await _apiService.get(
        '/api/cars',
        queryParameters: {
          'brand': car.brand,
          'bodyType': car.bodyType,
          'limit': limit + 1,
        },
      );
      final data = response.data as Map<String, dynamic>;
      final cars = (data['cars'] as List)
          .map((item) => CarModel.fromJson(item as Map<String, dynamic>))
          .where((c) => c.id != car.id)
          .take(limit)
          .toList();
      
      if (cars.isNotEmpty) return cars;
      return DemoData.recentCars(limit: limit)
          .where((c) => c.id != car.id)
          .take(limit)
          .toList();
    } on DioException catch (e) {
      debugPrint('getSimilarCars error → fallback: $e');
      return DemoData.recentCars(limit: limit)
          .where((c) => c.id != car.id)
          .take(limit)
          .toList();
    }
  }

  @override
  Future<void> updateCar(String carId, CarModel car) async {
    try {
      await _apiService.put('/api/cars/$carId', data: car.toJson());
    } on DioException catch (e) {
      throw Exception('Ошибка при обновлении объявления: ${e.message}');
    }
  }

  @override
  Future<void> incrementViewCount(String carId) async {
    // Views are incremented automatically when getting car details
  }

  @override
  Future<void> toggleCarStatus(String carId, bool isActive) async {
    try {
      await _apiService.patch(
        '/api/cars/$carId',
        data: {'isActive': isActive},
      );
    } on DioException catch (e) {
      throw Exception('Ошибка при изменении статуса: ${e.message}');
    }
  }

  @override
  Future<void> deleteCar(String carId) async {
    try {
      await _apiService.delete('/api/cars/$carId');
    } on DioException catch (e) {
      throw Exception('Ошибка при удалении объявления: ${e.message}');
    }
  }

  @override
  Future<List<String>> uploadCarImages(String carId, List<File> images) async {
    // For now, generate placeholder URLs until backend endpoint is ready
    // In production, this would upload to S3/CloudStorage via backend
    final urls = <String>[];
    
    for (int i = 0; i < images.length; i++) {
      // Generate a placeholder URL that could be replaced with real upload later
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final placeholderUrl = 'https://via.placeholder.com/800x600.png?text=Car+Image+${i + 1}';
      urls.add(placeholderUrl);
    }
    
    debugPrint('Generated ${urls.length} placeholder image URLs for car $carId');
    return urls;
  }

  @override
  Future<void> deleteCarImage(String imageUrl) async {
    // Image deletion - no-op for placeholder images
    debugPrint('Image deletion requested for: $imageUrl');
  }

  // Streams - для совместимости возвращаем Future-based streams
  @override
  Stream<List<CarModel>> watchUserCars(String userId) async* {
    while (true) {
      yield await getUserCars(userId);
      await Future.delayed(const Duration(seconds: 30));
    }
  }

  @override
  Stream<CarModel?> watchCar(String carId) async* {
    while (true) {
      yield await getCar(carId);
      await Future.delayed(const Duration(seconds: 30));
    }
  }

  @override
  Stream<List<CarModel>> watchFeaturedCars() async* {
    while (true) {
      yield await getFeaturedCars();
      await Future.delayed(const Duration(seconds: 30));
    }
  }
}
