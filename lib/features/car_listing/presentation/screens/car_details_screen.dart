import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/router/app_router.dart';
import '../../../car_listing/domain/models/car_model.dart';
import '../../../car_listing/domain/providers/car_providers.dart';
import '../../../favorites/domain/providers/favorites_providers.dart';

class CarDetailsScreen extends ConsumerWidget {
  const CarDetailsScreen({super.key, required this.carId});

  final String carId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carAsync = ref.watch(carDetailsProvider(carId));
    final favoriteIds = ref.watch(favoriteCarIdsProvider);
    final favoritesActions = ref.read(favoritesActionsProvider);

    return Scaffold(
      body: carAsync.when(
        data: (car) {
          if (car == null) {
            return _ErrorView(
              message: 'Объявление не найдено или было удалено.',
              onBack: () => context.pop(),
            );
          }
          final isFavorite = favoriteIds.contains(car.id);
          return _CarDetailsView(
            car: car,
            isFavorite: isFavorite,
            onToggleFavorite: () async {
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
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          message: 'Не удалось загрузить объявление.\n${error.toString()}',
          onBack: () => context.pop(),
        ),
      ),
    );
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

class _CarDetailsView extends StatefulWidget {
  const _CarDetailsView({
    required this.car,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final CarModel car;
  final bool isFavorite;
  final Future<void> Function() onToggleFavorite;

  @override
  State<_CarDetailsView> createState() => _CarDetailsViewState();
}

class _CarDetailsViewState extends State<_CarDetailsView> {
  int _currentImageIndex = 0;
  bool _favoriteInProgress = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final car = widget.car;
    final images = car.imageUrls.isNotEmpty ? car.imageUrls : [car.mainImageUrl];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 320,
          pinned: true,
          backgroundColor: colorScheme.surface,
          leading: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            onPressed: () => context.pop(),
          ),
          actions: [
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.share, color: Colors.white),
              ),
              onPressed: () => _shareCar(car),
            ),
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: widget.isFavorite ? Colors.redAccent : Colors.white,
                ),
              ),
              onPressed: _favoriteInProgress ? null : () async {
                setState(() => _favoriteInProgress = true);
                await widget.onToggleFavorite();
                if (mounted) {
                  setState(() => _favoriteInProgress = false);
                }
              },
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (index) {
                    setState(() => _currentImageIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final imageUrl = images[index];
                    return CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: colorScheme.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: colorScheme.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.directions_car,
                          size: 48,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentImageIndex + 1}/${images.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: colorScheme.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      car.formattedPrice,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${car.brand} ${car.model} ${car.year}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.pin_drop, size: 18, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            car.location,
                            style: TextStyle(color: colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.speed, size: 18, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          car.formattedMileage,
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.settings, size: 18, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          car.getTransmissionLabel(),
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SectionCard(
                title: 'Характеристики',
                children: [
                  _SpecRow(title: 'Год выпуска', value: car.year.toString()),
                  _SpecRow(title: 'Пробег', value: car.formattedMileage),
                  _SpecRow(title: 'Двигатель', value: '${car.engineVolume}L • ${car.getFuelTypeLabel()}'),
                  _SpecRow(title: 'КПП', value: car.getTransmissionLabel()),
                  _SpecRow(title: 'Тип кузова', value: car.getBodyTypeLabel()),
                  _SpecRow(title: 'Привод', value: car.getDriveTypeLabel()),
                  _SpecRow(title: 'Цвет', value: car.color),
                  _SpecRow(title: 'Состояние', value: car.getConditionLabel()),
                ],
              ),
              if (car.features != null && car.features!.isNotEmpty)
                _SectionCard(
                  title: 'Особенности',
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: car.features!.keys.map((key) {
                        final value = car.features![key];
                        final label = value is bool
                            ? (value ? '✅ $key' : '— $key')
                            : '$key: $value';
                        return Chip(label: Text(label));
                      }).toList(),
                    ),
                  ],
                ),
              _SectionCard(
                title: 'Описание',
                children: [
                  Text(
                    car.description,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              _SectionCard(
                title: 'Контакты продавца',
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.phone, color: colorScheme.primary),
                    title: Text(car.phoneNumber),
                    subtitle: Text(car.city),
                    trailing: FilledButton(
                      onPressed: () => _callPhone(car.phoneNumber),
                      child: const Text('Позвонить'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    );
  }

  void _shareCar(CarModel car) {
    final text = 'Auto Marketplace: ${car.brand} ${car.model} ${car.year} — ${car.formattedPrice}';
    Share.share(text);
  }

  Future<void> _callPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: isDark ? Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onBack});

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(height: 24),
            Text(
              message,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onBack,
              child: const Text('Вернуться назад'),
            ),
          ],
        ),
      ),
    );
  }
}
