import '../models/weather_model.dart';
import '../services/api_service.dart';

class WeatherRepository {
  final ApiService _apiService;
  final Map<String, WeatherModel> _cache = {};

  WeatherRepository(this._apiService);

  Future<WeatherModel> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    final key = '${latitude.toStringAsFixed(2)}_${longitude.toStringAsFixed(2)}';
    if (_cache.containsKey(key)) return _cache[key]!;

    final weather = await _apiService.fetchWeather(
      latitude: latitude,
      longitude: longitude,
    );
    _cache[key] = weather;
    return weather;
  }
}
