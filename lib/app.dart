import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'data/models/place_model.dart';
import 'presentation/screens/detail/detail_screen.dart';
import 'presentation/screens/main_screen.dart';
import 'providers/theme_provider.dart';

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const MainScreen(),
    ),
    GoRoute(
      path: '/detail',
      builder: (context, state) {
        final place = state.extra as PlaceModel;
        return DetailScreen(place: place);
      },
    ),
    GoRoute(
      path: '/map',
      redirect: (context, state) => '/',
    ),
    GoRoute(
      path: '/favorites',
      redirect: (context, state) => '/',
    ),
  ],
);

class SmartTravelApp extends ConsumerWidget {
  const SmartTravelApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    return MaterialApp.router(
      title: 'Smart Travel Companion',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}
