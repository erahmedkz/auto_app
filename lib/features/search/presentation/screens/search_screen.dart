import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../car_listing/domain/models/car_model.dart';
import '../../../favorites/domain/providers/favorites_providers.dart';
import '../../domain/models/saved_search.dart';
import '../../domain/models/search_filters.dart';
import '../../domain/providers/search_providers.dart';
import '../../domain/providers/saved_search_providers.dart';
import '../../../../shared/presentation/widgets/car_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final filters = ref.read(searchFiltersProvider);
    _controller = TextEditingController(text: filters.query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final filters = ref.watch(searchFiltersProvider);
    final resultsAsync = ref.watch(searchResultsProvider);
    final savedSearchesAsync = ref.watch(savedSearchesProvider);
    final favoriteIds = ref.watch(favoriteCarIdsProvider);
    final favoritesActions = ref.read(favoritesActionsProvider);
    final savedActions = ref.read(savedSearchActionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Поиск'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.filter),
            icon: const Icon(Icons.tune),
          ),
          IconButton(
            onPressed: () async {
              if (currentUser == null) {
                _showSnackBar(context, 'Войдите, чтобы сохранять запросы.');
                if (context.mounted) context.go(AppRoutes.login);
                return;
              }
              final name = await _showSaveDialog(context);
              if (!context.mounted) return;
              try {
                await savedActions.create(filters, name: name);
                if (!context.mounted) return;
                _showSnackBar(context, 'Поиск сохранён.');
              } on SavedSearchAuthRequired {
                if (context.mounted) context.go(AppRoutes.login);
              } catch (e) {
                if (!context.mounted) return;
                _showSnackBar(context, 'Не удалось сохранить поиск: $e');
              }
            },
            tooltip: 'Сохранить поиск',
            icon: const Icon(Icons.bookmark_add_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Марка, модель или ключевое слово',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filters.query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          ref.read(searchFiltersProvider.notifier).setQuery('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onChanged: ref.read(searchFiltersProvider.notifier).setQuery,
            ),
          ),
          savedSearchesAsync.when(
            data: (saved) => _SavedSearchesBar(
              searches: saved,
              onApply: (search) {
                _controller.text = search.filters.query;
                ref
                    .read(searchFiltersProvider.notifier)
                    .setFilters(search.filters);
              },
              onDelete: (search) async {
                try {
                  await savedActions.remove(search.id);
                  if (!context.mounted) return;
                } catch (e) {
                  if (!context.mounted) return;
                  _showSnackBar(context, 'Не удалось удалить: $e');
                }
              },
              onRename: (search) async {
                final newName =
                    await _showRenameDialog(context, search.name);
                if (newName == null || newName.trim().isEmpty) return;
                try {
                  await savedActions.rename(search.id, newName);
                  if (!context.mounted) return;
                } catch (e) {
                  if (!context.mounted) return;
                  _showSnackBar(context, 'Не удалось переименовать: $e');
                }
              },
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          _ActiveFilters(
            filters: filters,
            onClearAll: () => ref.read(searchFiltersProvider.notifier).reset(),
            onClearBrand: () => ref
                .read(searchFiltersProvider.notifier)
                .updateFilters(brand: null),
            onClearCity: () => ref
                .read(searchFiltersProvider.notifier)
                .updateFilters(city: null),
            onClearPrice: () => ref
                .read(searchFiltersProvider.notifier)
                .updateFilters(minPrice: null, maxPrice: null),
            onClearYear: () => ref
                .read(searchFiltersProvider.notifier)
                .updateFilters(minYear: null, maxYear: null),
          ),
          Expanded(
            child: resultsAsync.when(
              data: (cars) {
                if (cars.isEmpty) {
                  return const _EmptyState();
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemBuilder: (context, index) {
                    final car = cars[index];
                    final isFavorite = favoriteIds.contains(car.id);
                    return CarCard(
                      id: car.id,
                      imageUrl: car.mainImageUrl,
                      title: car.fullName,
                      price: car.formattedPrice,
                      year: car.year,
                      mileage: car.formattedMileage,
                      location: car.city,
                      isFavorite: isFavorite,
                      onTap: () => context.goToCarDetails(car.id),
                      onFavoriteToggle: () async =>
                          _toggleFavorite(context, favoritesActions, car),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: cars.length,
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _ErrorState(
                message: 'Не удалось выполнить поиск.\n${error.toString()}',
                onRetry: () => ref.invalidate(searchResultsProvider),
              ),
            ),
          ),
        ],
      ),
      );
  }

  Future<String?> _showSaveDialog(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Название подборки'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Например, Toyota Алматы',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<String?> _showRenameDialog(
    BuildContext context,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Переименовать подборку'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Новое название'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    FavoritesActions favoritesActions,
    CarModel car,
  ) async {
    try {
      await favoritesActions.toggleFavorite(car);
    } on FavoritesAuthRequiredException catch (_) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Войдите в аккаунт, чтобы добавлять в избранное.');
      if (context.mounted) context.go(AppRoutes.login);
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Не удалось изменить избранное: $e');
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _SavedSearchesBar extends StatelessWidget {
  const _SavedSearchesBar({
    required this.searches,
    required this.onApply,
    required this.onDelete,
    required this.onRename,
  });

  final List<SavedSearch> searches;
  final ValueChanged<SavedSearch> onApply;
  final ValueChanged<SavedSearch> onDelete;
  final ValueChanged<SavedSearch> onRename;

  @override
  Widget build(BuildContext context) {
    if (searches.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final search = searches[index];
          return GestureDetector(
            onLongPress: () => onRename(search),
            child: InputChip(
              label: Text(search.name),
              tooltip: search.description,
              onPressed: () => onApply(search),
              onDeleted: () => onDelete(search),
              deleteIcon: const Icon(Icons.close, size: 16),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: searches.length,
      ),
    );
  }
}

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({
    required this.filters,
    required this.onClearAll,
    required this.onClearBrand,
    required this.onClearCity,
    required this.onClearPrice,
    required this.onClearYear,
  });

  final SearchFilters filters;
  final VoidCallback onClearAll;
  final VoidCallback onClearBrand;
  final VoidCallback onClearCity;
  final VoidCallback onClearPrice;
  final VoidCallback onClearYear;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    if (filters.brand != null) {
      chips.add(_FilterChip(label: filters.brand!, onDeleted: onClearBrand));
    }
    if (filters.city != null) {
      chips.add(_FilterChip(label: filters.city!, onDeleted: onClearCity));
    }
    if (filters.minPrice != null || filters.maxPrice != null) {
      final from = filters.minPrice?.toStringAsFixed(0) ?? '0';
      final to = filters.maxPrice?.toStringAsFixed(0) ?? '∞';
      chips.add(_FilterChip(label: 'Цена: $from — $to', onDeleted: onClearPrice));
    }
    if (filters.minYear != null || filters.maxYear != null) {
      final from = filters.minYear?.toString() ?? '1900';
      final to = filters.maxYear?.toString() ?? '2024';
      chips.add(_FilterChip(label: 'Год: $from — $to', onDeleted: onClearYear));
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ...chips,
          TextButton(
            onPressed: onClearAll,
            child: const Text('Сбросить всё'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.onDeleted});

  final String label;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: onDeleted,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: AppTheme.primaryColor),
          const SizedBox(height: 16),
          const Text(
            'Нет объявлений по запросу',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Попробуйте изменить поисковый запрос или сбросить фильтры.',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Попробовать снова'),
            ),
          ],
        ),
      ),
    );
  }
}
