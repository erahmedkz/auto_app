import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_filters.freezed.dart';
part 'search_filters.g.dart';

@freezed
class SearchFilters with _$SearchFilters {
  const factory SearchFilters({
    @Default('') String query,
    String? brand,
    String? city,
    double? minPrice,
    double? maxPrice,
    int? minYear,
    int? maxYear,
  }) = _SearchFilters;

  const SearchFilters._();

  factory SearchFilters.fromJson(Map<String, dynamic> json) =>
      _$SearchFiltersFromJson(json);

  bool get hasActiveFilters {
    return query.isNotEmpty ||
        brand != null ||
        city != null ||
        minPrice != null ||
        maxPrice != null ||
        minYear != null ||
        maxYear != null;
  }
}
