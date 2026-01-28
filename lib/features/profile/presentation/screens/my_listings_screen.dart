import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../car_listing/domain/models/car_model.dart';
import '../../../car_listing/domain/providers/car_providers.dart';

class MyListingsScreen extends ConsumerWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои объявления'),
        actions: [
          IconButton(
            onPressed: () => context.go(AppRoutes.addCar),
            icon: const Icon(Icons.add),
            tooltip: 'Добавить объявление',
          ),
        ],
      ),
      body: currentUser == null
          ? _Unauthorized(onLogin: () => context.go(AppRoutes.login))
          : ref.watch(userCarsStreamProvider).when(
                data: (cars) {
                  if (cars.isEmpty) {
                    return const _EmptyState();
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: cars.length,
                    itemBuilder: (context, index) {
                      final car = cars[index];
                      return _ListingTile(car: car);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _ErrorState(
                  message: 'Не удалось загрузить объявления.\n${error.toString()}',
                  onRetry: () => ref.invalidate(userCarsStreamProvider),
                ),
              ),
    );
  }
}

class _ListingTile extends ConsumerWidget {
  const _ListingTile({required this.car});

  final CarModel car;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(carActionsProvider);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go('/car/${car.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      car.mainImageUrl,
                      width: 100,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 100,
                        height: 80,
                        color: Colors.grey[200],
                        alignment: Alignment.center,
                        child: const Icon(Icons.directions_car),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${car.brand} ${car.model} ${car.year}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          car.formattedPrice,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Просмотров: ${car.viewsCount}',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_ListingAction>(
                    onSelected: (action) async {
                      switch (action) {
                        case _ListingAction.edit:
                          context.go('${AppRoutes.editCar}/${car.id}');
                          break;
                        case _ListingAction.toggle:
                          await actions.toggleStatus(car, !car.isActive);
                          break;
                        case _ListingAction.delete:
                          final confirmed = await _confirmDeletion(context);
                          if (confirmed) {
                            await actions.deleteCar(car.id);
                          }
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: _ListingAction.edit,
                        child: Text('Редактировать'),
                      ),
                      PopupMenuItem(
                        value: _ListingAction.toggle,
                        child: Text(car.isActive ? 'Снять с публикации' : 'Опубликовать'),
                      ),
                      const PopupMenuItem(
                        value: _ListingAction.delete,
                        child: Text('Удалить'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: car.isActive
                          ? AppTheme.primaryColor.withValues(alpha: 0.15)
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      car.isActive ? 'Опубликовано' : 'Черновик',
                      style: TextStyle(
                        color: car.isActive ? AppTheme.primaryColor : Colors.grey[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Создано: ${car.createdAt.toLocal().toString().split(' ').first}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDeletion(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Удалить объявление?'),
            content: const Text('Это действие невозможно отменить.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Отмена'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Удалить'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _Unauthorized extends StatelessWidget {
  const _Unauthorized({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 64, color: AppTheme.primaryColor),
            const SizedBox(height: 16),
            const Text(
              'Войдите, чтобы управлять объявлениями',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Создание и управление объявлениями доступно только зарегистрированным пользователям.',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onLogin, child: const Text('Войти')),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_car_filled, size: 64, color: AppTheme.primaryColor),
            const SizedBox(height: 16),
            const Text(
              'У вас пока нет объявлений',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Нажмите кнопку "+" в правом верхнем углу, чтобы создать первое объявление.',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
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

enum _ListingAction { edit, toggle, delete }
