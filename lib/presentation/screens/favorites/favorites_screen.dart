import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/places_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/place_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(placesProvider);
    final favorites = state.places.where((p) => p.isFavorite).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Text(
                'My Favorites',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0, duration: 400.ms),
            ),
            Expanded(
              child: favorites.isEmpty
                  ? EmptyStateWidget(
                      title: 'No favorites yet',
                      subtitle: 'Start exploring and save your favorite places to see them here.',
                      icon: Icons.favorite_border_rounded,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final place = favorites[index];
                        return PlaceCardCompact(
                          place: place,
                          onTap: () => context.push('/detail', extra: place),
                          onFavoriteTap: () =>
                              ref.read(placesProvider.notifier).toggleFavorite(place.id),
                        )
                            .animate(delay: Duration(milliseconds: index * 80))
                            .fadeIn(duration: 400.ms)
                            .slideX(begin: 0.1, end: 0, duration: 400.ms);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
