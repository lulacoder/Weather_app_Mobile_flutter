import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'models/weather_models.dart';
import 'services/open_meteo_service.dart';
import 'utils/weather_code.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _service = OpenMeteoService();
  final _cityController = TextEditingController();

  WeatherForecast? _forecast;
  bool _loading = false;
  String? _error;
  String? _lastQuery;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _search(String city) async {
    final query = city.trim();
    if (query.isEmpty) {
      setState(() {
        _error = 'Type a city name to search.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _lastQuery = query;
    });

    try {
      final forecast = await _service.fetchForecastForCity(query);
      if (!mounted) return;
      setState(() {
        _forecast = forecast;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _refresh() async {
    final last = _lastQuery;
    if (last == null || last.isEmpty) return;
    await _search(last);
  }

  HourlyForecastPoint? _nextHour() {
    final forecast = _forecast;
    if (forecast == null || forecast.hourly.isEmpty) return null;
    final now = DateTime.now();
    for (final point in forecast.hourly) {
      if (!point.time.isBefore(now)) return point;
    }
    return forecast.hourly.last;
  }

  @override
  Widget build(BuildContext context) {
    final forecast = _forecast;
    final nextHour = _nextHour();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Weather App",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cityController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _loading ? null : _search,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        hintText: 'e.g. Lagos, London, Nairobi',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _loading
                        ? null
                        : () => _search(_cityController.text),
                    icon: const Icon(Icons.search),
                    label: const Text('Search'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      )
                    : forecast == null
                    ? const Center(
                        child: Text(
                          'Search a city to see the weather.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : _ForecastView(forecast: forecast, nextHour: nextHour),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForecastView extends StatelessWidget {
  final WeatherForecast forecast;
  final HourlyForecastPoint? nextHour;

  const _ForecastView({required this.forecast, required this.nextHour});

  @override
  Widget build(BuildContext context) {
    final currentInfo = weatherCodeInfo(forecast.current.weatherCode);
    final currentTime = DateFormat(
      'EEE, MMM d • HH:mm',
    ).format(forecast.current.time);

    final hourlyUpcoming = forecast.hourly
        .where((p) => !p.time.isBefore(DateTime.now()))
        .take(12)
        .toList(growable: false);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    forecast.location.displayName(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    currentTime,
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${forecast.current.temperatureC.toStringAsFixed(1)} °C',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Icon(currentInfo.icon, size: 64),
                  const SizedBox(height: 8),
                  Text(currentInfo.label, style: const TextStyle(fontSize: 22)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      _DetailChip(
                        label: 'Wind',
                        value:
                            '${forecast.current.windSpeedKmh.toStringAsFixed(0)} km/h',
                        icon: Icons.air,
                      ),
                      if (nextHour?.humidity != null)
                        _DetailChip(
                          label: 'Humidity',
                          value: '${nextHour!.humidity}%',
                          icon: Icons.water_drop,
                        ),
                      if (nextHour?.precipitationProbability != null)
                        _DetailChip(
                          label: 'Rain chance',
                          value: '${nextHour!.precipitationProbability}%',
                          icon: Icons.umbrella,
                        ),
                      _DetailChip(
                        label: 'Coords',
                        value:
                            '${forecast.location.latitude.toStringAsFixed(2)}, ${forecast.location.longitude.toStringAsFixed(2)}',
                        icon: Icons.place,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Hourly forecast',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: hourlyUpcoming.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final point = hourlyUpcoming[index];
                final info = weatherCodeInfo(point.weatherCode);
                final time = DateFormat('HH:mm').format(point.time);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          time,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Icon(info.icon, size: 28),
                        const SizedBox(height: 10),
                        Text('${point.temperatureC.toStringAsFixed(0)} °C'),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '7-day forecast',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: forecast.daily
                  .map((d) {
                    final info = weatherCodeInfo(d.weatherCode);
                    final day = DateFormat('EEE').format(d.date);
                    final range =
                        '${d.tempMinC.toStringAsFixed(0)}° / ${d.tempMaxC.toStringAsFixed(0)}°C';
                    final pop = d.precipitationProbabilityMax == null
                        ? null
                        : '${d.precipitationProbabilityMax}%';
                    return ListTile(
                      leading: Icon(info.icon),
                      title: Text(day),
                      subtitle: Text(info.label),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            range,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (pop != null)
                            Text(
                              'Rain $pop',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                        ],
                      ),
                    );
                  })
                  .toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
