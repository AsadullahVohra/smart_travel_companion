import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../providers/places_provider.dart';
import '../../widgets/custom_search_bar.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/filter_bottom_sheet.dart';
import '../../widgets/place_card.dart';
import '../../widgets/side_drawer.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(placesProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(placesProvider);
    final isOnlineAsync = ref.watch(isOnlineProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      drawer: const AppSideDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isDark),
            isOnlineAsync.maybeWhen(
              data: (online) => online ? const SizedBox() : _buildOfflineBanner(context),
              orElse: () => const SizedBox(),
            ),
            _buildSearchAndFilter(context, state),
            _buildFilterChips(context, state, isDark),
            Expanded(child: _buildBody(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () => Scaffold.of(ctx).openDrawer(),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: Icon(
                  Icons.menu_rounded,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Explore Places',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.notifications_outlined,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                  size: 22,
                ),
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0, duration: 400.ms);
  }

  Widget _buildOfflineBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.warning.withOpacity(0.15),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, color: AppColors.warning, size: 18),
          const SizedBox(width: 8),
          Text(
            "You're offline. Showing cached places.",
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.warning,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter(BuildContext context, PlacesState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: CustomSearchBar(
        onChanged: (q) => ref.read(placesProvider.notifier).search(q),
        onFilterTap: () => FilterBottomSheet.show(
          context,
          selectedCategory: state.categoryFilter,
          onCategoryChanged: (cat) => ref.read(placesProvider.notifier).setCategoryFilter(cat),
          onApply: () {},
          onClear: () => ref.read(placesProvider.notifier).setCategoryFilter(null),
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, PlacesState state, bool isDark) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildChip(context, 'All', PlaceFilter.all, state.filter, isDark),
          const SizedBox(width: 8),
          _buildChip(context, 'Favorites', PlaceFilter.favorites, state.filter, isDark),
          const SizedBox(width: 8),
          _buildChip(context, 'Recent', PlaceFilter.recent, state.filter, isDark),
        ],
      ),
    );
  }

  Widget _buildChip(BuildContext context, String label, PlaceFilter filter, PlaceFilter current, bool isDark) {
    final isSelected = filter == current;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      child: GestureDetector(
        onTap: () => ref.read(placesProvider.notifier).setFilter(filter),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : (isDark ? AppColors.darkText : AppColors.lightText),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PlacesState state) {
    if (state.isLoading) {
      return _buildShimmerList();
    }

    if (state.error != null && state.places.isEmpty) {
      return ref.watch(isOnlineProvider).maybeWhen(
        data: (online) => online
            ? ErrorStateWidget(
                message: state.error!,
                onRetry: () => ref.read(placesProvider.notifier).fetchPlaces(forceRefresh: true),
              )
            : OfflineStateWidget(
                onRetry: () => ref.read(placesProvider.notifier).fetchPlaces(forceRefresh: true),
              ),
        orElse: () => ErrorStateWidget(
          message: state.error!,
          onRetry: () => ref.read(placesProvider.notifier).fetchPlaces(forceRefresh: true),
        ),
      );
    }

    if (state.filteredPlaces.isEmpty) {
      return EmptyStateWidget(
        title: 'No places found',
        subtitle: 'Try adjusting your search\nor filter to find what\nyou\'re looking for.',
        icon: Icons.travel_explore_rounded,
        actionLabel: 'Clear Filters',
        onAction: () {
          ref.read(placesProvider.notifier).search('');
          ref.read(placesProvider.notifier).setFilter(PlaceFilter.all);
          ref.read(placesProvider.notifier).setCategoryFilter(null);
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(placesProvider.notifier).fetchPlaces(forceRefresh: true),
      color: AppColors.primary,
      child: AnimatedList(
        key: GlobalKey<AnimatedListState>(),
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 16),
        initialItemCount: state.filteredPlaces.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index, animation) {
          if (index >= state.filteredPlaces.length) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            );
          }
          final place = state.filteredPlaces[index];
          return SizeTransition(
            sizeFactor: animation,
            child: PlaceCard(
              place: place,
              index: index,
              onTap: () => context.push('/detail', extra: place),
              onFavoriteTap: () => ref.read(placesProvider.notifier).toggleFavorite(place.id),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: 5,
      itemBuilder: (_, index) => _buildShimmerCard(index),
    );
  }

  Widget _buildShimmerCard(int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 220,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .shimmer(duration: 1200.ms, color: isDark ? AppColors.darkBorder : AppColors.lightBorder);
  }
}
