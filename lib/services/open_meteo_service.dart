import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_models.dart';

class OpenMeteoService {
  final http.Client _client;

  OpenMeteoService({http.Client? client}) : _client = client ?? http.Client();

  Future<GeoLocation> geocodeCity(String city) async {
    final query = city.trim();
    if (query.isEmpty) {
      throw const FormatException('Please type a city name.');
    }

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '1',
      'language': 'en',
      'format': 'json',
    });

    final res = await _client.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Geocoding failed (${res.statusCode}).');
    }

    final body = jsonDecode(res.body);
    final results = (body['results'] as List?) ?? const [];
    if (results.isEmpty) {
      throw Exception('No results found for "$query".');
    }

    final first = results.first as Map<String, dynamic>;

    final name = (first['name'] as String?) ?? query;
    final country = first['country'] as String?;
    final admin1 = first['admin1'] as String?;
    final latitude = (first['latitude'] as num).toDouble();
    final longitude = (first['longitude'] as num).toDouble();
    final timezone = (first['timezone'] as String?) ?? 'auto';

    return GeoLocation(
      name: name,
      country: country,
      admin1: admin1,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    );
  }

  Future<WeatherForecast> fetchForecastForCity(String city) async {
    final location = await geocodeCity(city);
    return fetchForecast(location);
  }

  Future<WeatherForecast> fetchForecast(GeoLocation location) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': location.latitude.toString(),
      'longitude': location.longitude.toString(),
      'timezone': 'auto',
      'current':
          'temperature_2m,weather_code,wind_speed_10m,wind_direction_10m',
      'hourly':
          'temperature_2m,weather_code,precipitation_probability,relative_humidity_2m,wind_speed_10m',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset',
    });

    final res = await _client.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Forecast request failed (${res.statusCode}).');
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;

    final currentJson = body['current'] as Map<String, dynamic>;
    final current = CurrentConditions(
      time: DateTime.parse(currentJson['time'] as String),
      temperatureC: (currentJson['temperature_2m'] as num).toDouble(),
      weatherCode: (currentJson['weather_code'] as num).toInt(),
      windSpeedKmh: (currentJson['wind_speed_10m'] as num).toDouble(),
      windDirectionDegrees: (currentJson['wind_direction_10m'] as num)
          .toDouble(),
    );

    final hourly = _parseHourly(body['hourly'] as Map<String, dynamic>?);
    final daily = _parseDaily(body['daily'] as Map<String, dynamic>?);

    return WeatherForecast(
      location: location,
      current: current,
      hourly: hourly,
      daily: daily,
    );
  }

  List<HourlyForecastPoint> _parseHourly(Map<String, dynamic>? hourly) {
    if (hourly == null) return const [];

    final times = (hourly['time'] as List).cast<String>();
    final temps = (hourly['temperature_2m'] as List).cast<num>();
    final codes = (hourly['weather_code'] as List).cast<num>();

    final precip = (hourly['precipitation_probability'] as List?)?.cast<num>();
    final humidity = (hourly['relative_humidity_2m'] as List?)?.cast<num>();
    final wind = (hourly['wind_speed_10m'] as List?)?.cast<num>();

    final points = <HourlyForecastPoint>[];
    for (var i = 0; i < times.length; i++) {
      points.add(
        HourlyForecastPoint(
          time: DateTime.parse(times[i]),
          temperatureC: temps[i].toDouble(),
          weatherCode: codes[i].toInt(),
          precipitationProbability: precip == null ? null : precip[i].toInt(),
          humidity: humidity == null ? null : humidity[i].toInt(),
          windSpeedKmh: wind == null ? null : wind[i].toDouble(),
        ),
      );
    }

    return points;
  }

  List<DailyForecastPoint> _parseDaily(Map<String, dynamic>? daily) {
    if (daily == null) return const [];

    final times = (daily['time'] as List).cast<String>();
    final codes = (daily['weather_code'] as List).cast<num>();
    final maxT = (daily['temperature_2m_max'] as List).cast<num>();
    final minT = (daily['temperature_2m_min'] as List).cast<num>();

    final precip = (daily['precipitation_probability_max'] as List?)
        ?.cast<num>();
    final sunrise = (daily['sunrise'] as List?)?.cast<String>();
    final sunset = (daily['sunset'] as List?)?.cast<String>();

    final points = <DailyForecastPoint>[];
    for (var i = 0; i < times.length; i++) {
      points.add(
        DailyForecastPoint(
          date: DateTime.parse(times[i]),
          weatherCode: codes[i].toInt(),
          tempMaxC: maxT[i].toDouble(),
          tempMinC: minT[i].toDouble(),
          precipitationProbabilityMax: precip == null
              ? null
              : precip[i].toInt(),
          sunrise: sunrise == null ? null : DateTime.parse(sunrise[i]),
          sunset: sunset == null ? null : DateTime.parse(sunset[i]),
        ),
      );
    }

    return points;
  }
}
