import 'package:dio/dio.dart';
import '../models/place_model.dart';
import '../models/weather_model.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Accept': 'application/json'},
      ),
    );
  }

  Future<List<PlaceModel>> fetchPlaces({int page = 1, int limit = 20}) async {
    final response = await _dio.get(
      'https://jsonplaceholder.typicode.com/photos',
      queryParameters: {
        '_page': page,
        '_limit': limit,
      },
    );
    final List<dynamic> data = response.data;
    return data
        .asMap()
        .entries
        .map((e) => PlaceModel.fromApiPhoto(e.value as Map<String, dynamic>, e.key + (page - 1) * limit))
        .toList();
  }

  Future<WeatherModel> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _dio.get(
      'https://api.open-meteo.com/v1/forecast',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,wind_speed_10m,relative_humidity_2m,apparent_temperature,weather_code',
        'wind_speed_unit': 'kmh',
        'forecast_days': 1,
      },
    );
    return WeatherModel.fromJson(response.data as Map<String, dynamic>);
  }
}
