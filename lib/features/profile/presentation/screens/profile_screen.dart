import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../car_listing/domain/providers/car_providers.dart';
import '../../../favorites/domain/providers/favorites_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return _buildUnauthorized(isDark);
        }

        final userCarsAsync = ref.watch(userCarsProvider(user.id));
        final favoriteCarsAsync = ref.watch(favoriteCarsProvider);

        return Scaffold(
          backgroundColor: isDark ? AppColors.deepBlack : AppColors.offWhite,
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  expandedHeight: 200,
                  floating: false,
                  pinned: true,
                  backgroundColor: isDark ? AppColors.charcoal : AppColors.pureWhite,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.electricBlue.withValues(alpha: 0.7),
                            AppColors.neonCyan.withValues(alpha: 0.5),
                          ],
                        ),
                      ),
                      child: SafeArea(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                              child: CircleAvatar(
                                radius: 45,
                                backgroundColor: AppColors.electricBlue,
                                child: Text(
                                  user.name[0].toUpperCase(),
                                  style: GoogleFonts.inter(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${user.name} ${user.surname ?? ''}',
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.email,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () => context.go(AppRoutes.settings),
                    ),
                  ],
                ),
              ];
            },
            body: Column(
              children: [
                // Stats Row
                Container(
                  color: isDark ? AppColors.charcoal : AppColors.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem(
                        'Объявления',
                        userCarsAsync.when(
                          data: (cars) => cars.length.toString(),
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        Icons.directions_car,
                        AppColors.electricBlue,
                        isDark,
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                      _buildStatItem(
                        'Избранное',
                        favoriteCarsAsync.when(
                          data: (cars) => cars.length.toString(),
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        Icons.favorite,
                        AppColors.performanceRed,
                        isDark,
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      ),
                      _buildStatItem(
                        'Просмотры',
                        userCarsAsync.when(
                          data: (cars) {
                            final totalViews = cars.fold<int>(
                              0,
                              (sum, car) => sum + car.viewsCount,
                            );
                            return totalViews.toString();
                          },
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        Icons.visibility,
                        AppColors.neonCyan,
                        isDark,
                      ),
                    ],
                  ),
                ),

                // Tabs
                Container(
                  color: isDark ? AppColors.charcoal : AppColors.pureWhite,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppColors.electricBlue,
                    unselectedLabelColor: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    indicatorColor: AppColors.electricBlue,
                    tabs: const [
                      Tab(text: 'Мои объявления'),
                      Tab(text: 'Избранное'),
                    ],
                  ),
                ),

                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildMyListings(userCarsAsync, isDark),
                      _buildFavorites(favoriteCarsAsync, isDark),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.go(AppRoutes.addCar),
            backgroundColor: AppColors.electricBlue,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              'Добавить',
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Ошибка: $error')),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color, bool isDark) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }

  Widget _buildMyListings(AsyncValue carsAsync, bool isDark) {
    return carsAsync.when(
      data: (cars) {
        if (cars.isEmpty) {
          return _buildEmptyState(
            'Нет объявлений',
            'Создайте свое первое объявление',
            Icons.directions_car_outlined,
            isDark,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            final user = ref.read(authStateProvider).valueOrNull;
            if (user != null) {
              ref.invalidate(userCarsProvider(user.id));
            }
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cars.length,
            itemBuilder: (context, index) {
              final car = cars[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      car.mainImageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        color: isDark ? AppColors.slate : AppColors.lightGray,
                        child: const Icon(Icons.directions_car),
                      ),
                    ),
                  ),
                  title: Text(
                    car.fullName,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(car.formattedPrice, style: GoogleFonts.inter(color: AppColors.electricBlue)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.visibility, size: 14, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                          const SizedBox(width: 4),
                          Text('${car.viewsCount} просмотров', style: GoogleFonts.inter(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/car/${car.id}'),
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _buildErrorState(error.toString(), isDark),
    );
  }

  Widget _buildFavorites(AsyncValue carsAsync, bool isDark) {
    return carsAsync.when(
      data: (cars) {
        if (cars.isEmpty) {
          return _buildEmptyState(
            'Нет избранных',
            'Добавьте автомобили в избранное',
            Icons.favorite_border,
            isDark,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(favoriteCarsProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cars.length,
            itemBuilder: (context, index) {
              final car = cars[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      car.mainImageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        color: isDark ? AppColors.slate : AppColors.lightGray,
                        child: const Icon(Icons.directions_car),
                      ),
                    ),
                  ),
                  title: Text(
                    car.fullName,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(car.formattedPrice, style: GoogleFonts.inter(color: AppColors.electricBlue)),
                      const SizedBox(height: 4),
                      Text(car.city, style: GoogleFonts.inter(fontSize: 12)),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: AppColors.performanceRed),
                    onPressed: () async {
                      await ref.read(favoritesActionsProvider).removeFavorite(car.id);
                    },
                  ),
                  onTap: () => context.go('/car/${car.id}'),
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _buildErrorState(error.toString(), isDark),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.performanceRed,
            ),
            const SizedBox(height: 16),
            Text(
              'Ошибка загрузки',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: GoogleFonts.inter(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnauthorized(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 80,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
            const SizedBox(height: 16),
            Text(
              'Требуется авторизация',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Войдите чтобы управлять объявлениями',
              style: GoogleFonts.inter(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.login),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricBlue,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: Text(
                'Войти',
                style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
