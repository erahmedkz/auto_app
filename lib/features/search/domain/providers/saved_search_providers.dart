/// Saved Search Providers - PostgreSQL Backend
/// =============================================
/// Операция "НЕЗАВИСИМОСТЬ" - Свой Backend
/// =============================================

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/demo_data.dart';
import '../../../../core/providers/auth_provider.dart';
import '../models/saved_search.dart';
import '../models/search_filters.dart';
import '../repositories/saved_search_repository.dart';

final savedSearchesProvider =
    FutureProvider.autoDispose<List<SavedSearch>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return Future.value(DemoData.savedSearches());
  }
  final repository = ref.watch(savedSearchRepositoryProvider);
  return repository.fetch(user.id);
});

final savedSearchActionsProvider = Provider<SavedSearchActions>((ref) {
  return SavedSearchActions(ref);
});

class SavedSearchActions {
  SavedSearchActions(this._ref);

  final Ref _ref;
  static final _random = Random();

  SavedSearchRepository get _repository =>
      _ref.read(savedSearchRepositoryProvider);

  Future<void> create(SearchFilters filters, {String? name}) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      throw const SavedSearchAuthRequired();
    }

    final savedSearch = SavedSearch(
      id: _generateId(),
      name: name?.trim().isNotEmpty == true ? name!.trim() : _defaultName(filters),
      createdAt: DateTime.now(),
      filters: filters,
    );

    await _repository.save(user.id, savedSearch);
    _ref.invalidate(savedSearchesProvider);
  }

  Future<void> rename(String searchId, String newName) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      throw const SavedSearchAuthRequired();
    }

    await _repository.rename(user.id, searchId, newName.trim());
    _ref.invalidate(savedSearchesProvider);
  }

  Future<void> remove(String searchId) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      throw const SavedSearchAuthRequired();
    }

    await _repository.remove(user.id, searchId);
    _ref.invalidate(savedSearchesProvider);
  }

  String _generateId() => DateTime.now().microsecondsSinceEpoch.toString() +
      _random.nextInt(1 << 32).toString();

  String _defaultName(SearchFilters filters) {
    final parts = <String>[];
    if (filters.brand != null) parts.add(filters.brand!);
    if (filters.city != null) parts.add(filters.city!);
    if (filters.minPrice != null || filters.maxPrice != null) {
      final from = filters.minPrice?.toStringAsFixed(0) ?? '0';
      final to = filters.maxPrice?.toStringAsFixed(0) ?? '∞';
      parts.add('₸ $from—$to');
    }
    if (filters.minYear != null || filters.maxYear != null) {
      final from = filters.minYear?.toString() ?? '1900';
      final to = filters.maxYear?.toString() ?? '2024';
      parts.add('Год $from—$to');
    }
    if (parts.isEmpty) return 'Поиск от ${DateTime.now().toLocal().toString().split(' ').first}';
    return parts.join(' • ');
  }
}

class SavedSearchAuthRequired implements Exception {
  const SavedSearchAuthRequired();

  @override
  String toString() => 'Для сохранения поиска необходимо авторизоваться.';
}
