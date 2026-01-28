/// Saved Search Repository - PostgreSQL Backend
/// ==============================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// ==============================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/data/demo_data.dart';
import '../models/saved_search.dart';

class SavedSearchRepository {
  SavedSearchRepository(this._apiService);

  final ApiService _apiService;

  Future<List<SavedSearch>> fetch(String userId) async {
    try {
      final response = await _apiService.get('/api/users/$userId/saved-searches');
      final List<dynamic> rawList = response.data as List? ?? [];
      return rawList
          .map((value) => SavedSearch.fromJson(value as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      debugPrint('Fetch saved searches error: $e');
      // Return demo data as fallback
      return DemoData.savedSearches();
    }
  }

  Future<List<SavedSearch>> save(String userId, SavedSearch search) async {
    try {
      await _apiService.post(
        '/api/users/$userId/saved-searches',
        data: search.toJson(),
      );
      return await fetch(userId);
    } on DioException catch (e) {
      debugPrint('Save search error: $e');
      // Return demo data + new search as fallback
      final searches = DemoData.savedSearches();
      searches.add(search);
      return searches;
    }
  }

  Future<List<SavedSearch>> rename(
    String userId,
    String searchId,
    String newName,
  ) async {
    try {
      await _apiService.patch(
        '/api/users/$userId/saved-searches/$searchId',
        data: {'name': newName},
      );
      return await fetch(userId);
    } on DioException catch (e) {
      debugPrint('Rename search error: $e');
      final saved = DemoData.savedSearches();
      return saved
          .map((item) => item.id == searchId ? item.copyWith(name: newName) : item)
          .toList();
    }
  }

  Future<List<SavedSearch>> remove(String userId, String searchId) async {
    try {
      await _apiService.delete('/api/users/$userId/saved-searches/$searchId');
      return await fetch(userId);
    } on DioException catch (e) {
      debugPrint('Remove search error: $e');
      return DemoData.savedSearches()
          .where((item) => item.id != searchId)
          .toList();
    }
  }
}

final savedSearchRepositoryProvider = Provider<SavedSearchRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return SavedSearchRepository(apiService);
});
