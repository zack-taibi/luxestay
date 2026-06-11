import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import 'controllers/auth_controller.dart';
import 'controllers/hotel_controller.dart';
import 'controllers/booking_controller.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/profile_controller.dart';
import 'services/local_storage_service.dart';
import 'utils/app_theme.dart';
import 'utils/app_constants.dart';
import 'views/screens/splash_screen.dart';
import 'views/screens/auth_screen.dart';
import 'views/screens/main_shell_screen.dart';
import 'views/screens/hotel_list_screen.dart';
import 'views/screens/hotel_detail_screen.dart';
import 'views/screens/booking_form_screen.dart';
import 'views/screens/booking_confirmation_screen.dart';
import 'views/screens/my_bookings_screen.dart';
import 'views/screens/favorites_screen.dart';
import 'views/screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize sqflite for desktop platforms (Windows, Linux, macOS)
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Check session
  final storage = LocalStorageService.instance;
  final isLoggedIn = await storage.isLoggedIn();

  runApp(StayEaseApp(isLoggedIn: isLoggedIn));
}

/// Root app widget — sets up MultiProvider, theme, and routes
class StayEaseApp extends StatelessWidget {
  final bool isLoggedIn;

  const StayEaseApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => HotelController()),
        ChangeNotifierProvider(create: (_) => BookingController()),
        ChangeNotifierProvider(create: (_) => FavoritesController()),
        ChangeNotifierProvider(create: (_) => ProfileController()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        // ─── Initial Route ──────────────────────────────────────────────────
        initialRoute: AppConstants.routeSplash,
        // ─── Routes ─────────────────────────────────────────────────────────
        routes: {
          AppConstants.routeSplash: (context) => const SplashScreen(),
          AppConstants.routeAuth: (context) => const AuthScreen(),
          AppConstants.routeHome: (context) => const MainShellScreen(),
          AppConstants.routeHotelList: (context) => const HotelListScreen(),
          AppConstants.routeHotelDetail: (context) => const HotelDetailScreen(),
          AppConstants.routeBookingForm: (context) => const BookingFormScreen(),
          AppConstants.routeBookingConfirm: (context) => const BookingConfirmationScreen(),
          AppConstants.routeMyBookings: (context) => const MyBookingsScreen(),
          AppConstants.routeFavorites: (context) => const FavoritesScreen(),
          AppConstants.routeProfile: (context) => const ProfileScreen(),
        },
        // ─── Splash gets session info ────────────────────────────────────────
        onGenerateRoute: (settings) {
          if (settings.name == AppConstants.routeSplash) {
            return PageRouteBuilder(
              settings: RouteSettings(
                name: settings.name,
                arguments: {'isLoggedIn': isLoggedIn},
              ),
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const SplashScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 400),
            );
          }
          return null;
        },
        // ─── Page transition ─────────────────────────────────────────────────
        builder: (context, child) {
          return ScrollConfiguration(
            behavior: _NoGlowScrollBehavior(),
            child: child!,
          );
        },
      ),
    );
  }
}

/// Removes the default scroll glow effect for a cleaner feel
class _NoGlowScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }
}

