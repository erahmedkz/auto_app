import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../car_listing/domain/models/car_model.dart';
import '../../../car_listing/domain/providers/car_providers.dart';
import '../../domain/models/search_filters.dart';

final searchFiltersProvider =
    StateNotifierProvider<SearchFiltersNotifier, SearchFilters>(
  (ref) => SearchFiltersNotifier(),
);

class SearchFiltersNotifier extends StateNotifier<SearchFilters> {
  SearchFiltersNotifier() : super(const SearchFilters());

  Timer? _debounce;

  void setFilters(SearchFilters filters) {
    state = filters;
  }

  void setQuery(String value) {
    final trimmed = value.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      state = state.copyWith(query: trimmed);
    });
  }

  void updateFilters({
    String? brand,
    String? city,
    double? minPrice,
    double? maxPrice,
    int? minYear,
    int? maxYear,
  }) {
    state = state.copyWith(
      brand: brand,
      city: city,
      minPrice: minPrice,
      maxPrice: maxPrice,
      minYear: minYear,
      maxYear: maxYear,
    );
  }

  void reset() {
    state = const SearchFilters();
  }
}

final searchResultsProvider =
    FutureProvider.autoDispose<List<CarModel>>((ref) async {
  final repository = ref.watch(carRepositoryProvider);
  final filters = ref.watch(searchFiltersProvider);

  final query = filters.query.trim();
  final effectiveQuery = query.length >= 2 ? query : null;

  return repository.searchCars(
    query: effectiveQuery,
    brand: filters.brand,
    city: filters.city,
    minPrice: filters.minPrice,
    maxPrice: filters.maxPrice,
    minYear: filters.minYear,
    maxYear: filters.maxYear,
    limit: 50,
  );
});
