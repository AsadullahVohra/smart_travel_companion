import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/weather_model.dart';
import 'app_providers.dart';

final weatherProvider = FutureProvider.family<WeatherModel, ({double lat, double lon})>(
  (ref, coords) async {
    return ref.watch(weatherRepositoryProvider).getWeather(
          latitude: coords.lat,
          longitude: coords.lon,
        );
  },
);
