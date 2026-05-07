import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/place_model.dart';

class CacheService {
  static const String _placesKey = 'cached_places';
  static const String _favoritesKey = 'favorite_ids';
  static const String _cacheTimeKey = 'cache_timestamp';
  static const Duration _cacheValidity = Duration(hours: 1);

  final SharedPreferences _prefs;

  CacheService(this._prefs);

  bool get isCacheValid {
    final timestamp = _prefs.getInt(_cacheTimeKey);
    if (timestamp == null) return false;
    final cached = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateTime.now().difference(cached) < _cacheValidity;
  }

  Future<void> cachePlaces(List<PlaceModel> places) async {
    final jsonList = places.map((p) => p.toJson()).toList();
    await _prefs.setString(_placesKey, jsonEncode(jsonList));
    await _prefs.setInt(_cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
  }

  List<PlaceModel>? getCachedPlaces() {
    final jsonStr = _prefs.getString(_placesKey);
    if (jsonStr == null) return null;
    final List<dynamic> jsonList = jsonDecode(jsonStr);
    return jsonList.map((j) => PlaceModel.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<void> saveFavoriteIds(Set<int> ids) async {
    await _prefs.setStringList(_favoritesKey, ids.map((id) => id.toString()).toList());
  }

  Set<int> getFavoriteIds() {
    final list = _prefs.getStringList(_favoritesKey) ?? [];
    return list.map((s) => int.parse(s)).toSet();
  }

  Future<void> clearCache() async {
    await _prefs.remove(_placesKey);
    await _prefs.remove(_cacheTimeKey);
  }
}
