/// Favorites Providers - PostgreSQL Backend
/// =========================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// =========================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../car_listing/domain/models/car_model.dart';
import '../models/favorite_model.dart';
import '../repositories/favorites_repository.dart';

/// Провайдер репозитория работы с избранным.
final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return FavoritesRepositoryImpl(apiService: apiService);
});

/// Поток избранных объявлений текущего пользователя.
final favoritesStreamProvider =
    StreamProvider.autoDispose<List<FavoriteModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return const Stream<List<FavoriteModel>>.empty();
  }
  final repository = ref.watch(favoritesRepositoryProvider);
  return repository.watchUserFavorites(user.id);
});

/// Поток ID избранных автомобилей текущего пользователя.
final favoriteCarIdsProvider = Provider.autoDispose<Set<String>>((ref) {
  return ref.watch(favoritesStreamProvider).maybeWhen(
        data: (favorites) => favorites.map((favorite) => favorite.carId).toSet(),
        orElse: () => <String>{},
      );
});

/// Провайдер избранных машин с полными данными
final favoriteCarsProvider = FutureProvider.autoDispose<List<CarModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return [];
  }
  final repository = ref.watch(favoritesRepositoryProvider);
  return await repository.getFavoriteCars(user.id);
});

/// Сервис для действий над избранным (toggle, очистка и т.п.).
final favoritesActionsProvider = Provider<FavoritesActions>((ref) {
  return FavoritesActions(ref);
});

class FavoritesActions {
  FavoritesActions(this._ref);

  final Ref _ref;

  FavoritesRepository get _repository => _ref.read(favoritesRepositoryProvider);

  /// Добавить в избранное
  Future<void> addFavorite(String carId) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      throw const FavoritesAuthRequiredException();
    }
    await _repository.addToFavoritesById(user.id, carId);
    // Инвалидируем провайдеры для обновления UI
    _ref.invalidate(favoritesStreamProvider);
    _ref.invalidate(favoriteCarsProvider);
  }

  /// Убрать из избранного
  Future<void> removeFavorite(String carId) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      throw const FavoritesAuthRequiredException();
    }
    await _repository.removeFromFavorites(user.id, carId);
    // Инвалидируем провайдеры для обновления UI
    _ref.invalidate(favoritesStreamProvider);
    _ref.invalidate(favoriteCarsProvider);
  }

  /// Переключает состояние "избранное" для объявления.
  Future<void> toggleFavorite(CarModel car) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      throw const FavoritesAuthRequiredException();
    }

    final isFavorite = await _repository.isFavorite(user.id, car.id);
    if (isFavorite) {
      await removeFavorite(car.id);
    } else {
      await addFavorite(car.id);
    }
  }

  Future<void> clearFavorites() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      throw const FavoritesAuthRequiredException();
    }
    await _repository.clearAllFavorites(user.id);
    _ref.invalidate(favoritesStreamProvider);
    _ref.invalidate(favoriteCarsProvider);
  }
}

class FavoritesAuthRequiredException implements Exception {
  const FavoritesAuthRequiredException();

  @override
  String toString() => 'Для использования избранного необходимо авторизоваться.';
}
