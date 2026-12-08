import 'package:material_ui/material_ui.dart';

import 'api_service.dart';

class LiveConditionsPage extends StatefulWidget {
  const LiveConditionsPage({super.key});

  @override
  State<LiveConditionsPage> createState() => _LiveConditionsPageState();
}

class _LiveConditionsPageState extends State<LiveConditionsPage> {
  late Future<List<Map<String, dynamic>>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<List<Map<String, dynamic>>> _loadData() {
    return Future.wait([
      AquaPredictApi.getLatest(),
      AquaPredictApi.getCurrentWeather(),
    ]);
  }

  Future<void> _refresh() async {
    final next = _loadData();
    setState(() => _dataFuture = next);
    try {
      await next;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Could not load conditions.\n${snapshot.error}'));
        }

        final latest = snapshot.data![0];
        final weather = snapshot.data![1];

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Current Water Conditions',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Text('Live readings from Taman Rimba Templer'),
              const SizedBox(height: 12),
              _conditionTile(
                Icons.water_drop,
                'Water level',
                '${_number(latest['water_level'])} cm',
                'Ultrasonic sensor',
              ),
              _conditionTile(
                Icons.trending_up,
                'Rate of rise',
                '${_number(latest['rate_of_rise'])} cm/min',
                'Latest sensor calculation',
              ),
              _conditionTile(
                Icons.warning_amber,
                'Device warning',
                _risk(latest['device_risk']),
                'ESP32 threshold result',
              ),
              _conditionTile(
                Icons.analytics_outlined,
                'ML assessment',
                _risk(latest['predicted_risk']),
                'Demo model prediction',
              ),
              const SizedBox(height: 20),
              const Text(
                'Current Weather',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _conditionTile(
                Icons.thermostat,
                'Temperature',
                '${_number(weather['temperature'], decimals: 1)} °C',
                weather['description']?.toString() ?? 'Conditions unavailable',
              ),
              _conditionTile(
                Icons.water,
                'Humidity',
                '${weather['humidity'] ?? '—'}%',
                'OpenWeather',
              ),
              _conditionTile(
                Icons.air,
                'Wind speed',
                '${_number(weather['wind_speed_kmh'], decimals: 1)} km/h',
                'OpenWeather',
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget _conditionTile(IconData icon, String title, String value, String detail) {
  return Card(
    child: ListTile(
      leading: Icon(icon, color: const Color(0xFF087EA4)),
      title: Text(title),
      subtitle: Text(detail),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
        textAlign: TextAlign.end,
      ),
    ),
  );
}

String _risk(dynamic value) {
  final risk = value?.toString().toUpperCase() ?? 'UNKNOWN';
  return ['LOW', 'MODERATE', 'HIGH'].contains(risk) ? risk : 'UNKNOWN';
}

String _number(dynamic value, {int decimals = 2}) {
  final number = double.tryParse(value?.toString() ?? '');
  return number == null ? '—' : number.toStringAsFixed(decimals);
}