import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'themes/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/image_screen.dart';
import 'screens/video_screen.dart';
import 'screens/credit_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const UpscalorApp());
}

class UpscalorApp extends StatelessWidget {
  const UpscalorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Upscalor AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: AppTheme.backgroundColor,
        fontFamily: 'Poppins',
      ),
      routerConfig: _router,
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/images',
      builder: (context, state) => const ImageScreen(),
    ),
    GoRoute(
      path: '/videos',
      builder: (context, state) => const VideoScreen(),
    ),
    GoRoute(
      path: '/credits',
      builder: (context, state) => const CreditScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
