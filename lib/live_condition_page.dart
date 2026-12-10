import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'app_ui.dart';

class LiveConditionsPage extends StatefulWidget {
  const LiveConditionsPage({super.key});

  @override
  State<LiveConditionsPage> createState() => _LiveConditionsPageState();
}

class _LiveConditionsPageState extends State<LiveConditionsPage> {
  late Future<List<Object>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<List<Object>> _loadData() => Future.wait<Object>([
        AquaPredictApi.getLatest(),
        AquaPredictApi.getCurrentWeather(),
        AquaPredictApi.getForecast(),
      ]);

  Future<void> _refresh() async {
    final next = _loadData();
    setState(() => _dataFuture = next);
    try {
      await next;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Object>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingPanel(label: 'Loading real-time conditions…');
          }
          if (snapshot.hasError) {
            return ErrorPanel(
              message: apiErrorMessage(snapshot.error!),
              onRetry: () => _refresh(),
            );
          }

          final latest = snapshot.data![0] as Map<String, dynamic>;
          final weather = snapshot.data![1] as Map<String, dynamic>;
          final forecast = snapshot.data![2] as List<Map<String, dynamic>>;
          final updated = latest['timestamp_MYT'];
          final waterLevel = numberValue(latest['water_level']);
          final rate = numberValue(latest['rate_of_rise']);
          final stale = readingIsStale(updated);
          final invalidLevel = waterLevel != null && waterLevel < 0;
          final rateState = rate == null
              ? 'No rate available'
              : rate > 0
                  ? 'Rising'
                  : rate < 0
                      ? 'Falling'
                      : 'Steady';
          final firstForecast = forecast.isEmpty ? null : forecast.first;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
              children: [
                const PageHeading(
                  title: 'Current Water Conditions',
                  subtitle: 'Real-time sensor readings',
                ),
                if (stale || invalidLevel) ...[
                  const SizedBox(height: 10),
                  NoticeBox(
                    title: stale
                        ? 'Sensor reading is out of date'
                        : 'Check the water-level sensor',
                    message: stale
                        ? 'The last Firebase reading is more than 30 minutes old.'
                        : 'A negative water level was returned by the API and is shown below as received.',
                    icon: Icons.warning_amber_rounded,
                    warning: true,
                  ),
                ],
                const SizedBox(height: 9),
                MetricRow(
                  icon: Icons.water,
                  title: 'Water Level',
                  state: invalidLevel ? 'Check sensor' : 'Latest reading',
                  value:
                      '${formatNumber(latest['water_level'], decimals: 2)} cm',
                  detail: formatTimestamp(updated),
                  tint: const Color(0xFFEAF3F8),
                ),
                const Divider(height: 1, color: aquaLine),
                MetricRow(
                  icon: Icons.waves,
                  title: 'Rate of Rise',
                  state: rateState,
                  value:
                      '${formatNumber(latest['rate_of_rise'], decimals: 2)} cm/min',
                  tint: const Color(0xFFEAF5EF),
                ),
                const Divider(height: 1, color: aquaLine),
                MetricRow(
                  icon: Icons.sensors,
                  title: 'Device Warning',
                  state: 'ESP32 threshold result',
                  value: normalizedRisk(latest['device_risk']),
                  tint: const Color(0xFFFFF4DF),
                ),
                const Divider(height: 1, color: aquaLine),
                MetricRow(
                  icon: Icons.analytics_outlined,
                  title: 'ML Assessment',
                  state: 'Model result from API',
                  value: normalizedRisk(latest['predicted_risk']),
                  tint: const Color(0xFFF0EBF8),
                ),
                const SizedBox(height: 27),
                const PageHeading(
                  title: 'Weather Information',
                  subtitle: 'Short-term impacts on surges · OpenWeather',
                ),
                const SizedBox(height: 5),
                MetricRow(
                  icon: weatherIcon(firstForecast?['summary_forecast'] ??
                      weather['description']),
                  title: 'Forecast',
                  state: firstForecast?['date']?.toString() ??
                      'Current conditions',
                  value: firstForecast?['summary_forecast']?.toString() ??
                      weather['description']?.toString() ??
                      '—',
                  detail: firstForecast?['date']?.toString(),
                  tint: const Color(0xFFFFF4DF),
                ),
                const Divider(height: 1, color: aquaLine),
                MetricRow(
                  icon: Icons.air,
                  title: 'Wind',
                  state: 'Current local wind',
                  value: '${formatNumber(weather['wind_speed_kmh'])} km/h',
                  tint: const Color(0xFFEAF2F8),
                ),
                const Divider(height: 1, color: aquaLine),
                MetricRow(
                  icon: Icons.thermostat,
                  title: 'Temperature',
                  state:
                      weather['description']?.toString() ?? 'Current weather',
                  value: '${formatNumber(weather['temperature'])}°C',
                  tint: const Color(0xFFEAF3F8),
                ),
                const Divider(height: 1, color: aquaLine),
                MetricRow(
                  icon: Icons.water_drop_outlined,
                  title: 'Humidity',
                  state: 'Current local humidity',
                  value: '${weather['humidity'] ?? '—'}%',
                  tint: const Color(0xFFF0EBF8),
                ),
                const SizedBox(height: 14),
                const Center(
                  child: SourceNote(
                    icon: Icons.cloud_done_outlined,
                    text: 'Pull down to refresh',
                  ),
                ),
              ],
            ),
          );
        },
      );
}
