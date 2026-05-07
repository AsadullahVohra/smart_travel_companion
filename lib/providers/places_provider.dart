import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/place_model.dart';
import '../data/repositories/places_repository.dart';
import 'app_providers.dart';

enum PlaceFilter { all, favorites, recent }

class PlacesState {
  final List<PlaceModel> places;
  final List<PlaceModel> filteredPlaces;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final String searchQuery;
  final PlaceFilter filter;
  final String? categoryFilter;
  final int currentPage;
  final bool hasMore;

  const PlacesState({
    this.places = const [],
    this.filteredPlaces = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.searchQuery = '',
    this.filter = PlaceFilter.all,
    this.categoryFilter,
    this.currentPage = 1,
    this.hasMore = true,
  });

  PlacesState copyWith({
    List<PlaceModel>? places,
    List<PlaceModel>? filteredPlaces,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    String? searchQuery,
    PlaceFilter? filter,
    String? categoryFilter,
    int? currentPage,
    bool? hasMore,
    bool clearError = false,
  }) {
    return PlacesState(
      places: places ?? this.places,
      filteredPlaces: filteredPlaces ?? this.filteredPlaces,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

final placesProvider = StateNotifierProvider<PlacesNotifier, PlacesState>((ref) {
  return PlacesNotifier(ref.watch(placesRepositoryProvider));
});

class PlacesNotifier extends StateNotifier<PlacesState> {
  final PlacesRepository _repo;

  PlacesNotifier(this._repo) : super(const PlacesState()) {
    fetchPlaces();
  }

  Future<void> fetchPlaces({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: true, clearError: true, currentPage: 1);
    try {
      final places = await _repo.getPlaces(forceRefresh: forceRefresh, page: 1);
      state = state.copyWith(
        places: places,
        filteredPlaces: _applyFilters(places, state.searchQuery, state.filter, state.categoryFilter),
        isLoading: false,
        currentPage: 1,
        hasMore: places.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final newPlaces = await _repo.getPlaces(page: nextPage);
      final allPlaces = <PlaceModel>[...state.places, ...newPlaces];
      state = state.copyWith(
        places: allPlaces,
        filteredPlaces: _applyFilters(allPlaces, state.searchQuery, state.filter, state.categoryFilter),
        isLoadingMore: false,
        currentPage: nextPage,
        hasMore: newPlaces.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  void search(String query) {
    state = state.copyWith(
      searchQuery: query,
      filteredPlaces: _applyFilters(state.places, query, state.filter, state.categoryFilter),
    );
  }

  void setFilter(PlaceFilter filter) {
    state = state.copyWith(
      filter: filter,
      filteredPlaces: _applyFilters(state.places, state.searchQuery, filter, state.categoryFilter),
    );
  }

  void setCategoryFilter(String? category) {
    state = state.copyWith(
      categoryFilter: category,
      filteredPlaces: _applyFilters(state.places, state.searchQuery, state.filter, category),
    );
  }

  Future<void> toggleFavorite(int placeId) async {
    await _repo.toggleFavorite(placeId);
    final updated = state.places.map((p) {
      if (p.id == placeId) return p.copyWith(isFavorite: !p.isFavorite);
      return p;
    }).toList();
    state = state.copyWith(
      places: updated,
      filteredPlaces: _applyFilters(updated, state.searchQuery, state.filter, state.categoryFilter),
    );
  }

  List<PlaceModel> _applyFilters(
    List<PlaceModel> places,
    String query,
    PlaceFilter filter,
    String? category,
  ) {
    var result = places;

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result.where((p) =>
          p.name.toLowerCase().contains(q) ||
          p.country.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q)).toList();
    }

    if (filter == PlaceFilter.favorites) {
      result = result.where((p) => p.isFavorite).toList();
    }

    if (category != null && category.isNotEmpty) {
      result = result.where((p) => p.category == category).toList();
    }

    return result;
  }

  List<PlaceModel> get favorites => state.places.where((p) => p.isFavorite).toList();
}
