/// Auth Repository - PostgreSQL Backend
/// =====================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// =====================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../../../../core/services/api_service.dart';

class AuthRepository {
  final ApiService _apiService;

  AuthRepository({required ApiService apiService}) : _apiService = apiService;

  /// Регистрация нового пользователя
  Future<UserModel> registerWithEmail({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    try {
      final response = await _apiService.post(
        '/api/auth/register',
        data: {
          'email': email,
          'password': password,
          'name': name,
          'phone': phone,
        },
      );

      final data = response.data as Map<String, dynamic>;
      
      // Сохраняем токен
      await _apiService.setAuthToken(data['token']);

      return UserModel.fromJson(data['user']);
    } on DioException catch (e) {
      String message;
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        message = 'Не удалось подключиться к серверу. Проверьте подключение.';
      } else if (e.response?.statusCode == 409) {
        message = 'Пользователь с таким email уже существует';
      } else {
        message = e.response?.data?['error']?.toString() ?? 'Ошибка регистрации';
      }
      throw Exception(message);
    } catch (e) {
      throw Exception('Ошибка регистрации: ${e.toString()}');
    }
  }

  /// Вход по email и паролю
  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final response = await _apiService.post(
        '/api/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = response.data as Map<String, dynamic>;
      
      // Сохраняем токен
      await _apiService.setAuthToken(data['token']);

      return UserModel.fromJson(data['user']);
    } on DioException catch (e) {
      String message;
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        message = 'Не удалось подключиться к серверу. Проверьте подключение.';
      } else if (e.response?.statusCode == 401) {
        message = 'Неверный email или пароль';
      } else {
        message = e.response?.data?['error']?.toString() ?? 'Ошибка входа в аккаунт';
      }
      throw Exception(message);
    } catch (e) {
      throw Exception('Ошибка входа: ${e.toString()}');
    }
  }

  /// Получить текущего пользователя
  Future<UserModel?> getCurrentUser() async {
    try {
      if (!_apiService.isAuthenticated) return null;

      final response = await _apiService.get('/api/auth/me');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _apiService.setAuthToken(null);
        return null;
      }
      debugPrint('Get current user error: $e');
      return null;
    } catch (e) {
      // Любая другая ошибка - просто возвращаем null
      debugPrint('Get current user unknown error: $e');
      return null;
    }
  }

  /// Выход
  Future<void> signOut() async {
    try {
      await _apiService.post('/api/auth/logout');
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      await _apiService.setAuthToken(null);
    }
  }

  /// Обновить профиль
  Future<void> updateProfile({
    String? displayName,
    String? photoURL,
    String? phone,
  }) async {
    try {
      await _apiService.patch(
        '/api/users/me',
        data: {
          if (displayName != null) 'name': displayName,
          if (phone != null) 'phone': phone,
        },
      );
    } on DioException catch (e) {
      final message = e.response?.data?['error'] ?? 'Ошибка обновления профиля';
      throw Exception(message);
    }
  }

  /// Проверка авторизации
  bool get isAuthenticated => _apiService.isAuthenticated;

  // Заглушки для методов которые могут понадобиться
  Future<void> signInWithGoogle() async {
    throw Exception('Google Sign-In временно недоступен. Используйте вход по Email.');
  }

  Future<void> signInWithApple() async {
    throw Exception('Apple Sign-In временно недоступен. Используйте вход по Email.');
  }

  Future<void> resetPassword(String email) async {
    // For demo purposes, just simulate success or throw friendly error
    throw Exception('Функция сброса пароля будет добавлена в следующем обновлении.');
  }

  Future<void> updateEmail(String newEmail) async {
    throw Exception('Смена email временно недоступна.');
  }

  Future<void> updatePassword(String newPassword) async {
    throw Exception('Смена пароля временно недоступна.');
  }

  Future<void> deleteAccount() async {
    throw Exception('Удаление аккаунта временно недоступно.');
  }
}
