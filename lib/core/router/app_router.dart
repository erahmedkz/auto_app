import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/landing/presentation/screens/landing_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/car_listing/presentation/screens/car_details_screen.dart';
import '../../features/car_listing/presentation/screens/add_car_screen.dart';
import '../../features/car_listing/presentation/screens/edit_car_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/search/presentation/screens/filter_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/my_listings_screen.dart';
import '../../features/favorites/presentation/screens/favorites_screen.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../shared/presentation/screens/error_screen.dart';
import '../../shared/presentation/widgets/bottom_nav_bar.dart';
import '../providers/auth_provider.dart';

// Route names
class AppRoutes {
  static const String splash = '/splash';
  static const String landing = '/landing';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/';
  static const String search = '/search';
  static const String filter = '/search/filter';
  static const String carDetails = '/car'; // Base path without :id
  static const String addCar = '/add-car';
  static const String editCar = '/edit-car';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String myListings = '/profile/listings';
  static const String favorites = '/favorites';
  static const String chatList = '/chats';
  static const String chatDetail = '/chats';
  static const String settings = '/settings';
}

// Shell route keys for bottom navigation
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

// App Router Provider
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.forgotPassword;
      final isPublicRoute = state.matchedLocation == AppRoutes.splash ||
          state.matchedLocation == AppRoutes.landing ||
          state.matchedLocation == AppRoutes.onboarding;
      
      // If user is not logged in and trying to access protected routes
      if (!isLoggedIn && !isAuthRoute && !isPublicRoute) {
        return AppRoutes.login;
      }
      
      // If user is logged in and trying to access auth routes
      if (isLoggedIn && isAuthRoute) {
        return AppRoutes.home;
      }
      
      return null;
    },
    routes: [
      // Splash Screen
      GoRoute(
        path: AppRoutes.splash,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      
      // Landing Page
      GoRoute(
        path: AppRoutes.landing,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LandingScreen(),
      ),
      
      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      
      // Auth Routes
      GoRoute(
        path: AppRoutes.login,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      
      // Car Details - TOP LEVEL ROUTE (before shell)
      GoRoute(
        path: '/car/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final carId = state.pathParameters['id'] ?? '';
          return CarDetailsScreen(carId: carId);
        },
      ),
      
      // Edit Car Route
      GoRoute(
        path: '/edit-car/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final carId = state.pathParameters['id'] ?? '';
          return EditCarScreen(carId: carId);
        },
      ),
      
      // Settings - TOP LEVEL (has back button)
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      
      // Chat Routes (outside of bottom nav)
      GoRoute(
        path: AppRoutes.chatList,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ChatListScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final chatId = state.pathParameters['id'] ?? '';
              return ChatDetailScreen(chatId: chatId);
            },
          ),
        ],
      ),
      
      // Main App with Bottom Navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => BottomNavBarScreen(child: child),
        routes: [
          // Home Tab
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          
          // Search Tab
          GoRoute(
            path: AppRoutes.search,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SearchScreen(),
            ),
            routes: [
              GoRoute(
                path: 'filter',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const FilterScreen(),
              ),
            ],
          ),
          
          // Add Car Tab
          GoRoute(
            path: AppRoutes.addCar,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AddCarScreen(),
            ),
          ),
          
          // Favorites Tab
          GoRoute(
            path: AppRoutes.favorites,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FavoritesScreen(),
            ),
          ),
          
          // Profile Tab
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const EditProfileScreen(),
              ),
              GoRoute(
                path: 'listings',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const MyListingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    
    // Error Page
    errorBuilder: (context, state) => ErrorScreen(
      error: state.error?.toString() ?? 'Unknown error occurred',
    ),
  );
});

// Extension for navigation helpers
extension GoRouterExtension on BuildContext {
  void goHome() => go(AppRoutes.home);
  void goToLogin() => go(AppRoutes.login);
  void goToRegister() => go(AppRoutes.register);
  void goToSearch() => go(AppRoutes.search);
  void goToProfile() => go(AppRoutes.profile);
  void goToFavorites() => go(AppRoutes.favorites);
  void goToAddCar() => go(AppRoutes.addCar);
  void goToCarDetails(String id) => go('/car/$id');
  void goToEditCar(String id) => go('/edit-car/$id');
  void goToChatDetail(String id) => go('${AppRoutes.chatList}/$id');
  void goToSettings() => go(AppRoutes.settings);
}
