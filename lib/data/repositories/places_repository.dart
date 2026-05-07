import '../models/place_model.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

class PlacesRepository {
  final ApiService _apiService;
  final CacheService _cacheService;

  PlacesRepository(this._apiService, this._cacheService);

  Future<List<PlaceModel>> getPlaces({bool forceRefresh = false, int page = 1}) async {
    if (!forceRefresh && page == 1 && _cacheService.isCacheValid) {
      final cached = _cacheService.getCachedPlaces();
      if (cached != null && cached.isNotEmpty) {
        final favoriteIds = _cacheService.getFavoriteIds();
        return cached.map((p) => p.copyWith(isFavorite: favoriteIds.contains(p.id))).toList();
      }
    }

    final places = await _apiService.fetchPlaces(page: page);
    final favoriteIds = _cacheService.getFavoriteIds();
    final enriched = places.map((p) => p.copyWith(isFavorite: favoriteIds.contains(p.id))).toList();

    if (page == 1) {
      await _cacheService.cachePlaces(enriched);
    }

    return enriched;
  }

  Future<void> toggleFavorite(int placeId) async {
    final ids = _cacheService.getFavoriteIds();
    if (ids.contains(placeId)) {
      ids.remove(placeId);
    } else {
      ids.add(placeId);
    }
    await _cacheService.saveFavoriteIds(ids);
  }

  Set<int> getFavoriteIds() => _cacheService.getFavoriteIds();
}
