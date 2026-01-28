/// Favorites Repository - PostgreSQL Backend
/// ==========================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// ==========================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/favorite_model.dart';
import '../../../car_listing/domain/models/car_model.dart';
import '../../../../core/services/api_service.dart';

abstract class FavoritesRepository {
  Future<String> addToFavorites(String userId, CarModel car);
  Future<void> addToFavoritesById(String userId, String carId);
  Future<List<FavoriteModel>> getUserFavorites(String userId);
  Future<List<CarModel>> getFavoriteCars(String userId);
  Future<bool> isFavorite(String userId, String carId);
  Future<List<String>> getFavoriteCarIds(String userId);
  Future<void> removeFromFavorites(String userId, String carId);
  Future<void> clearAllFavorites(String userId);
  Future<void> updateCarData(String carId, CarModel car);
  Stream<List<FavoriteModel>> watchUserFavorites(String userId);
  Stream<bool> watchIsFavorite(String userId, String carId);
  Stream<int> watchFavoriteCount(String userId);
}

class FavoritesRepositoryImpl implements FavoritesRepository {
  final ApiService _apiService;

  FavoritesRepositoryImpl({required ApiService apiService}) : _apiService = apiService;

  @override
  Future<String> addToFavorites(String userId, CarModel car) async {
    try {
      await _apiService.post('/api/favorites/${car.id}');
      return car.id;
    } on DioException catch (e) {
      throw Exception('Ошибка при добавлении в избранное: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  @override
  Future<void> addToFavoritesById(String userId, String carId) async {
    try {
      await _apiService.post('/api/favorites/$carId');
    } on DioException catch (e) {
      throw Exception('Ошибка при добавлении в избранное: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  @override
  Future<List<FavoriteModel>> getUserFavorites(String userId) async {
    try {
      final response = await _apiService.get('/api/favorites');
      final data = response.data as List;
      
      return data.map((item) {
        final map = item as Map<String, dynamic>;
        return FavoriteModel(
          id: map['id']?.toString() ?? '',
          userId: userId,
          carId: map['id']?.toString() ?? '',
          createdAt: DateTime.tryParse(map['favoritedAt']?.toString() ?? '') ?? DateTime.now(),
          carBrand: map['brand']?.toString(),
          carModel: map['model']?.toString(),
          carYear: map['year'] as int?,
          carPrice: (map['price'] as num?)?.toDouble(),
          carImageUrl: map['mainImageUrl']?.toString() ?? map['main_image_url']?.toString(),
          carLocation: map['location']?.toString(),
          carMileage: map['mileage'] as int?,
        );
      }).toList();
    } on DioException catch (e) {
      debugPrint('Get favorites error: $e');
      return [];
    }
  }

  @override
  Future<List<CarModel>> getFavoriteCars(String userId) async {
    try {
      final response = await _apiService.get('/api/favorites');
      final data = response.data as List;
      
      return data.map((item) {
        final map = item as Map<String, dynamic>;
        return CarModel.fromJson(map);
      }).toList();
    } on DioException catch (e) {
      debugPrint('Get favorite cars error: $e');
      return [];
    }
  }

  @override
  Future<bool> isFavorite(String userId, String carId) async {
    try {
      final response = await _apiService.get('/api/favorites/check/$carId');
      return response.data['isFavorite'] == true;
    } on DioException catch (e) {
      debugPrint('Check favorite error: $e');
      return false;
    }
  }

  @override
  Future<List<String>> getFavoriteCarIds(String userId) async {
    try {
      final favorites = await getUserFavorites(userId);
      return favorites.map((f) => f.carId).toList();
    } catch (e) {
      debugPrint('Get favorite car IDs error: $e');
      return [];
    }
  }

  @override
  Future<void> removeFromFavorites(String userId, String carId) async {
    try {
      await _apiService.delete('/api/favorites/$carId');
    } on DioException catch (e) {
      throw Exception('Ошибка при удалении из избранного: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  @override
  Future<void> clearAllFavorites(String userId) async {
    try {
      final favorites = await getUserFavorites(userId);
      for (final favorite in favorites) {
        await removeFromFavorites(userId, favorite.carId);
      }
    } catch (e) {
      throw Exception('Ошибка при очистке избранного: $e');
    }
  }

  @override
  Future<void> updateCarData(String carId, CarModel car) async {
    // Not needed for API-based approach
  }

  @override
  Stream<List<FavoriteModel>> watchUserFavorites(String userId) async* {
    // Сначала сразу отдаём данные
    yield await getUserFavorites(userId);
    
    // Потом периодически обновляем
    while (true) {
      await Future.delayed(const Duration(seconds: 30));
      try {
        yield await getUserFavorites(userId);
      } catch (e) {
        debugPrint('Watch favorites error: $e');
      }
    }
  }

  @override
  Stream<bool> watchIsFavorite(String userId, String carId) async* {
    yield await isFavorite(userId, carId);
    
    while (true) {
      await Future.delayed(const Duration(seconds: 10));
      try {
        yield await isFavorite(userId, carId);
      } catch (e) {
        debugPrint('Watch is favorite error: $e');
      }
    }
  }

  @override
  Stream<int> watchFavoriteCount(String userId) async* {
    await for (final favorites in watchUserFavorites(userId)) {
      yield favorites.length;
    }
  }
}
