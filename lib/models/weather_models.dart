class GeoLocation {
  final String name;
  final String? country;
  final String? admin1;
  final double latitude;
  final double longitude;
  final String timezone;

  const GeoLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.timezone,
    this.country,
    this.admin1,
  });

  String displayName() {
    final parts = <String>[name];
    if (admin1 != null && admin1!.trim().isNotEmpty) {
      parts.add(admin1!);
    }
    if (country != null && country!.trim().isNotEmpty) {
      parts.add(country!);
    }
    return parts.join(', ');
  }
}

class CurrentConditions {
  final DateTime time;
  final double temperatureC;
  final int weatherCode;
  final double windSpeedKmh;
  final double windDirectionDegrees;

  const CurrentConditions({
    required this.time,
    required this.temperatureC,
    required this.weatherCode,
    required this.windSpeedKmh,
    required this.windDirectionDegrees,
  });
}

class HourlyForecastPoint {
  final DateTime time;
  final double temperatureC;
  final int weatherCode;
  final int? precipitationProbability;
  final int? humidity;
  final double? windSpeedKmh;

  const HourlyForecastPoint({
    required this.time,
    required this.temperatureC,
    required this.weatherCode,
    this.precipitationProbability,
    this.humidity,
    this.windSpeedKmh,
  });
}

class DailyForecastPoint {
  final DateTime date;
  final int weatherCode;
  final double tempMaxC;
  final double tempMinC;
  final int? precipitationProbabilityMax;
  final DateTime? sunrise;
  final DateTime? sunset;

  const DailyForecastPoint({
    required this.date,
    required this.weatherCode,
    required this.tempMaxC,
    required this.tempMinC,
    this.precipitationProbabilityMax,
    this.sunrise,
    this.sunset,
  });
}

class WeatherForecast {
  final GeoLocation location;
  final CurrentConditions current;
  final List<HourlyForecastPoint> hourly;
  final List<DailyForecastPoint> daily;

  const WeatherForecast({
    required this.location,
    required this.current,
    required this.hourly,
    required this.daily,
  });
}
