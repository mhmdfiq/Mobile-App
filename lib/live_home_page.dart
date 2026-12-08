import 'package:material_ui/material_ui.dart';
import 'api_service.dart';

class LiveHomePage extends StatefulWidget {
  const LiveHomePage({super.key});

  @override
  State<LiveHomePage> createState() => _LiveHomePageState();
}

class _LiveHomePageState extends State<LiveHomePage> {
  late Future<_HomeData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<_HomeData> _loadData() async {
    final results = await Future.wait<Object>([
      AquaPredictApi.getLatest(),
      AquaPredictApi.getCurrentWeather(),
      AquaPredictApi.getForecast(),
    ]);

    return _HomeData(
      latest: results[0] as Map<String, dynamic>,
      weather: results[1] as Map<String, dynamic>,
      forecast: results[2] as List<Map<String, dynamic>>,
    );
  }

  Future<void> _refresh() async {
    final next = _loadData();
    setState(() => _dataFuture = next);
    try {
      await next;
    } catch (_) {
      // The error is shown by FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomeData>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not load live data.\n${snapshot.error}'),
            ),
          );
        }

        final data = snapshot.data!;
        final latest = data.latest;
        final weather = data.weather;
        final deviceRisk = _risk(latest['device_risk']);
        final modelRisk = _risk(latest['predicted_risk']);
        final iconCode = weather['icon']?.toString() ?? '';

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Taman Rimba Templer',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Text('Rawang, Selangor'),
              const SizedBox(height: 14),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('LIVE WATER STATUS',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      Text(
                        '${_number(latest['water_level'])} cm',
                        style: const TextStyle(
                            fontSize: 30, fontWeight: FontWeight.bold),
                      ),
                      Text(
                          'Rate of rise: ${_number(latest['rate_of_rise'])} cm/min'),
                      const SizedBox(height: 12),
                      Text('Device warning: $deviceRisk'),
                      Text('ML assessment: $modelRisk'),
                      const SizedBox(height: 8),
                      Text(
                        'Updated: ${latest['timestamp_MYT'] ?? 'Unknown'}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CURRENT WEATHER',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (RegExp(r'^\d{2}[dn]$').hasMatch(iconCode))
                            Image.network(
                              'https://openweathermap.org/img/wn/$iconCode@2x.png',
                              width: 64,
                              height: 64,
                              errorBuilder: (context, error, stack) =>
                                  const Icon(Icons.cloud, size: 48),
                            )
                          else
                            const Icon(Icons.cloud, size: 48),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_number(weather['temperature'], decimals: 1)}°C',
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(weather['description']?.toString() ??
                                    'Conditions unavailable'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Text('Humidity: ${weather['humidity'] ?? '—'}%'),
                      Text(
                          'Wind: ${_number(weather['wind_speed_kmh'], decimals: 1)} km/h'),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),
              const Text('Daily forecast',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              for (final day in data.forecast)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.wb_cloudy_outlined),
                    title: Text(day['date']?.toString() ?? '—'),
                    subtitle: Text(
                        day['summary_forecast']?.toString() ?? '—'),
                    trailing: Text(
                      '${_number(day['min_temp'], decimals: 0)}° / '
                      '${_number(day['max_temp'], decimals: 0)}°C',
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeData {
  const _HomeData({
    required this.latest,
    required this.weather,
    required this.forecast,
  });

  final Map<String, dynamic> latest;
  final Map<String, dynamic> weather;
  final List<Map<String, dynamic>> forecast;
}

String _risk(dynamic value) {
  final risk = value?.toString().toUpperCase() ?? 'UNKNOWN';
  return ['LOW', 'MODERATE', 'HIGH'].contains(risk) ? risk : 'UNKNOWN';
}

String _number(dynamic value, {int decimals = 2}) {
  final number = double.tryParse(value?.toString() ?? '');
  return number == null ? '—' : number.toStringAsFixed(decimals);
}
