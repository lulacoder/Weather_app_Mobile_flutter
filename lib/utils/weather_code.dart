import 'package:flutter/material.dart';

class WeatherCodeInfo {
  final String label;
  final IconData icon;

  const WeatherCodeInfo(this.label, this.icon);
}

// Open-Meteo weather codes:
// https://open-meteo.com/en/docs
WeatherCodeInfo weatherCodeInfo(int code) {
  // Keep mapping simple and user-friendly.
  switch (code) {
    case 0:
      return const WeatherCodeInfo('Clear', Icons.wb_sunny);
    case 1:
    case 2:
      return const WeatherCodeInfo('Partly cloudy', Icons.wb_cloudy);
    case 3:
      return const WeatherCodeInfo('Overcast', Icons.cloud);
    case 45:
    case 48:
      return const WeatherCodeInfo('Fog', Icons.foggy);
    case 51:
    case 53:
    case 55:
      return const WeatherCodeInfo('Drizzle', Icons.grain);
    case 56:
    case 57:
      return const WeatherCodeInfo('Freezing drizzle', Icons.ac_unit);
    case 61:
    case 63:
    case 65:
      return const WeatherCodeInfo('Rain', Icons.umbrella);
    case 66:
    case 67:
      return const WeatherCodeInfo('Freezing rain', Icons.ac_unit);
    case 71:
    case 73:
    case 75:
      return const WeatherCodeInfo('Snow', Icons.ac_unit);
    case 77:
      return const WeatherCodeInfo('Snow grains', Icons.ac_unit);
    case 80:
    case 81:
    case 82:
      return const WeatherCodeInfo('Rain showers', Icons.beach_access);
    case 85:
    case 86:
      return const WeatherCodeInfo('Snow showers', Icons.ac_unit);
    case 95:
      return const WeatherCodeInfo('Thunderstorm', Icons.thunderstorm);
    case 96:
    case 99:
      return const WeatherCodeInfo('Thunderstorm (hail)', Icons.thunderstorm);
    default:
      return const WeatherCodeInfo('Weather', Icons.cloud);
  }
}
