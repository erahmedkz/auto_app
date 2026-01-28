import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../favorites/domain/providers/favorites_providers.dart';
import '../../domain/providers/car_providers.dart';

class CarDetailScreen extends ConsumerStatefulWidget {
  final String carId;

  const CarDetailScreen({super.key, required this.carId});

  @override
  ConsumerState<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends ConsumerState<CarDetailScreen> with SingleTickerProviderStateMixin {
  int _currentImageIndex = 0;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final carAsync = ref.watch(carByIdProvider(widget.carId));
    final favoriteIds = ref.watch(favoriteCarIdsProvider);
    final favoritesActions = ref.read(favoritesActionsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.deepBlack : AppColors.offWhite,
      body: carAsync.when(
        data: (car) {
          if (car == null) {
            return _buildNotFound(isDark);
          }

          final isFavorite = favoriteIds.contains(car.id);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // App Bar with Image Gallery
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                backgroundColor: isDark ? AppColors.charcoal : AppColors.pureWhite,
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
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? AppColors.performanceRed : Colors.white,
                      ),
                    ),
                    onPressed: () async {
                      if (isFavorite) {
                        await favoritesActions.removeFavorite(car.id);
                      } else {
                        await favoritesActions.addFavorite(car.id);
                      }
                    },
                  ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.share, color: Colors.white),
                    ),
                    onPressed: () {
                      Share.share(
                        'Проверьте этот автомобиль: ${car.fullName} за ${car.formattedPrice}',
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (car.imageUrls.isNotEmpty)
                        CarouselSlider.builder(
                          itemCount: car.imageUrls.length,
                          itemBuilder: (context, index, realIndex) {
                            return CachedNetworkImage(
                              imageUrl: car.imageUrls[index],
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: isDark ? AppColors.slate : AppColors.lightGray,
                                child: const Center(child: CircularProgressIndicator()),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: isDark ? AppColors.slate : AppColors.lightGray,
                                child: const Icon(Icons.directions_car, size: 80),
                              ),
                            );
                          },
                          options: CarouselOptions(
                            height: 400,
                            viewportFraction: 1.0,
                            autoPlay: false,
                            onPageChanged: (index, reason) {
                              setState(() {
                                _currentImageIndex = index;
                              });
                            },
                          ),
                        ),
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: car.imageUrls.asMap().entries.map((entry) {
                            return Container(
                              width: _currentImageIndex == entry.key ? 24 : 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: _currentImageIndex == entry.key
                                    ? AppColors.electricBlue
                                    : Colors.white.withValues(alpha: 0.5),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      Positioned(
                        bottom: 40,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_currentImageIndex + 1}/${car.imageUrls.length}',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Car Info
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _animationController,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.charcoal : AppColors.pureWhite,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title & Price
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    car.fullName,
                                    style: GoogleFonts.inter(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        car.city,
                                        style: GoogleFonts.inter(
                                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Price Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.electricBlue.withValues(alpha: 0.1),
                                AppColors.neonCyan.withValues(alpha: 0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.electricBlue.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Цена',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                car.formattedPrice,
                                style: GoogleFonts.inter(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.electricBlue,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Key Specs
                        _buildKeySpecs(car, isDark),

                        const SizedBox(height: 24),

                        // Description
                        Text(
                          'Описание',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          car.description,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            height: 1.6,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Full Specs
                        Text(
                          'Характеристики',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSpecsTable(car, isDark),

                        const SizedBox(height: 100), // Space for bottom bar
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _buildError(isDark, error.toString()),
      ),
      bottomNavigationBar: carAsync.when(
        data: (car) => car != null ? _buildBottomBar(context, car, isDark) : null,
        loading: () => null,
        error: (_, __) => null,
      ),
    );
  }

  Widget _buildKeySpecs(car, bool isDark) {
    final specs = [
      {'icon': Icons.calendar_today, 'label': 'Год', 'value': '${car.year}'},
      {'icon': Icons.speed, 'label': 'Пробег', 'value': car.formattedMileage},
      {'icon': Icons.local_gas_station, 'label': 'Объем', 'value': '${car.engineVolume} л'},
      {'icon': Icons.settings, 'label': 'КПП', 'value': _getTransmissionName(car.transmission)},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: specs.map((spec) {
        return Container(
          width: (MediaQuery.of(context).size.width - 52) / 2,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.slate : AppColors.lightGray,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                spec['icon'] as IconData,
                color: AppColors.electricBlue,
                size: 24,
              ),
              const SizedBox(height: 8),
              Text(
                spec['label'] as String,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                spec['value'] as String,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSpecsTable(car, bool isDark) {
    final specs = [
      ['Тип кузова', _getBodyTypeName(car.bodyType)],
      ['Топливо', _getFuelTypeName(car.fuelType)],
      ['Привод', _getDriveTypeName(car.driveType)],
      ['Цвет', car.color],
      ['Состояние', _getConditionName(car.condition)],
      if (car.vin != null) ['VIN', car.vin],
      if (car.plateNumber != null) ['Гос. номер', car.plateNumber],
    ];

    return Column(
      children: specs.map((spec) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                spec[0],
                style: GoogleFonts.inter(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              Text(
                spec[1],
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomBar(BuildContext context, car, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.charcoal : AppColors.pureWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  // TODO: Call action
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Звонок продавцу...')),
                  );
                },
                icon: const Icon(Icons.phone),
                label: const Text('Позвонить'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: AppColors.electricBlue),
                  foregroundColor: AppColors.electricBlue,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Chat action
                  context.go(AppRoutes.chatList);
                },
                icon: const Icon(Icons.message),
                label: const Text('Написать'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.electricBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFound(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
          const SizedBox(height: 16),
          Text(
            'Объявление не найдено',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('На главную'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(bool isDark, String error) {
    return Center(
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
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => ref.invalidate(carByIdProvider(widget.carId)),
            child: const Text('Повторить'),
          ),
        ],
      ),
    );
  }

  String _getTransmissionName(String type) {
    switch (type) {
      case 'manual': return 'Механика';
      case 'automatic': return 'Автомат';
      case 'cvt': return 'Вариатор';
      case 'robot': return 'Робот';
      default: return type;
    }
  }

  String _getBodyTypeName(String type) {
    switch (type) {
      case 'sedan': return 'Седан';
      case 'suv': return 'Внедорожник';
      case 'hatchback': return 'Хэтчбек';
      case 'coupe': return 'Купе';
      case 'minivan': return 'Минивэн';
      case 'pickup': return 'Пикап';
      case 'universal': return 'Универсал';
      default: return type;
    }
  }

  String _getFuelTypeName(String type) {
    switch (type) {
      case 'petrol': return 'Бензин';
      case 'diesel': return 'Дизель';
      case 'electric': return 'Электро';
      case 'hybrid': return 'Гибрид';
      case 'gas': return 'Газ';
      default: return type;
    }
  }

  String _getDriveTypeName(String type) {
    switch (type) {
      case 'fwd': return 'Передний';
      case 'rwd': return 'Задний';
      case 'awd': return 'Полный';
      default: return type;
    }
  }

  String _getConditionName(String type) {
    switch (type) {
      case 'new': return 'Новый';
      case 'used': return 'Б/У';
      case 'damaged': return 'Битый';
      default: return type;
    }
  }
}
