/// Car Providers - PostgreSQL Backend
/// ===================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// ===================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/auth_provider.dart';
import '../models/car_model.dart';
import '../repositories/car_repository.dart';

/// Provides an instance of [CarRepository] backed by PostgreSQL API.
final carRepositoryProvider = Provider<CarRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return CarRepositoryImpl(apiService: apiService);
});

/// Поток объявлений текущего пользователя.
final userCarsStreamProvider =
    StreamProvider.autoDispose<List<CarModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return const Stream<List<CarModel>>.empty();
  }
  return ref.watch(carRepositoryProvider).watchUserCars(user.id);
});

/// Загружает последние активные объявления.
final recentCarsProvider = FutureProvider.autoDispose<List<CarModel>>((ref) {
  final repository = ref.watch(carRepositoryProvider);
  return repository.getRecentCars(limit: 20);
});

/// Возвращает избранные/рекомендованные объявления.
final featuredCarsProvider = FutureProvider.autoDispose<List<CarModel>>((ref) {
  final repository = ref.watch(carRepositoryProvider);
  return repository.getFeaturedCars();
});

/// Получает конкретное объявление по `carId`.
final carDetailsProvider =
    FutureProvider.autoDispose.family<CarModel?, String>((ref, carId) {
  final repository = ref.watch(carRepositoryProvider);
  if (carId.isEmpty) return Future.value(null);
  return repository.getCar(carId);
});

/// Алиас для carDetailsProvider для совместимости
final carByIdProvider = carDetailsProvider;

/// Получает объявления конкретного пользователя по userId
final userCarsProvider =
    FutureProvider.autoDispose.family<List<CarModel>, String>((ref, userId) {
  final repository = ref.watch(carRepositoryProvider);
  if (userId.isEmpty) return Future.value([]);
  return repository.getUserCars(userId);
});

final carActionsProvider = Provider<CarActions>((ref) {
  return CarActions(ref);
});

class CarActions {
  CarActions(this._ref);

  final Ref _ref;

  CarRepository get _repository => _ref.read(carRepositoryProvider);

  Future<void> toggleStatus(CarModel car, bool isActive) async {
    await _repository.toggleCarStatus(car.id, isActive);
  }

  Future<void> deleteCar(String carId) async {
    await _repository.deleteCar(carId);
  }
}
