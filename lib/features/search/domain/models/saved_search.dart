import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'search_filters.dart';

part 'saved_search.freezed.dart';
part 'saved_search.g.dart';

@freezed
class SavedSearch with _$SavedSearch {
  const SavedSearch._();

  // ignore: invalid_annotation_target
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SavedSearch({
    required String id,
    required String name,
    required DateTime createdAt,
    required SearchFilters filters,
  }) = _SavedSearch;

  factory SavedSearch.fromJson(Map<String, dynamic> json) =>
      _$SavedSearchFromJson(json);

  factory SavedSearch.fromEncoded(String value) {
    final map = jsonDecode(value) as Map<String, dynamic>;
    return SavedSearch.fromJson(map);
  }

  String encode() => jsonEncode(toJson());

  String get description {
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
    if (parts.isEmpty) return 'Без фильтров';
    return parts.join(' • ');
  }
}
