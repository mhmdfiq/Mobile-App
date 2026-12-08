import 'package:material_ui/material_ui.dart';

import 'api_service.dart';

class LiveWarningsPage extends StatefulWidget {
  const LiveWarningsPage({super.key});

  @override
  State<LiveWarningsPage> createState() => _LiveWarningsPageState();
}

class _LiveWarningsPageState extends State<LiveWarningsPage> {
  late Future<List<Object>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<List<Object>> _loadData() {
    return Future.wait<Object>([
      AquaPredictApi.getLatest(),
      AquaPredictApi.getHistory(),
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
    return FutureBuilder<List<Object>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Could not load warnings.\n${snapshot.error}'));
        }

        final latest = snapshot.data![0] as Map<String, dynamic>;
        final history = snapshot.data![1] as List<Map<String, dynamic>>;
        final deviceRisk = _risk(latest['device_risk']);
        final modelRisk = _risk(latest['predicted_risk']);
        final events = history.where((row) {
          return ['HIGH', 'MODERATE'].contains(_risk(row['device_risk'])) ||
              ['HIGH', 'MODERATE'].contains(_risk(row['predicted_risk']));
        }).toList().reversed.take(10).toList();

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Risk & Alerts',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Text('Latest results from the monitoring system'),
              const SizedBox(height: 14),
              _riskCard(
                'ESP32 device warning',
                deviceRisk,
                'Threshold-based local warning from the device.',
              ),
              _riskCard(
                'ML model prediction',
                modelRisk,
                'Demo prediction only; it is separate from the device warning.',
              ),
              const SizedBox(height: 18),
              const Text(
                'Recent elevated readings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (events.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.check_circle_outline),
                    title: Text('No elevated readings in loaded history'),
                  ),
                )
              else
                for (final row in events)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.warning_amber,
                        color: _colorFor(_risk(row['device_risk'])),
                      ),
                      title: Text(
                        'Device: ${_risk(row['device_risk'])} · '
                        'ML: ${_risk(row['predicted_risk'])}',
                      ),
                      subtitle: Text(
                        'Water level: ${row['water_level'] ?? '—'} cm · '
                        '${_formatTime(row['timestamp_MYT'])}',
                      ),
                    ),
                  ),
              const SizedBox(height: 18),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Prototype warning display. The ML result is a demo prediction, '
                    'not a validated flood-safety forecast. Follow local authorities '
                    'and on-site safety instructions.',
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

Widget _riskCard(String title, String risk, String detail) {
  final color = _colorFor(risk);
  return Card(
    child: ListTile(
      leading: Icon(Icons.circle, color: color),
      title: Text(title),
      subtitle: Text(detail),
      trailing: Text(
        risk,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

String _risk(dynamic value) {
  final risk = value?.toString().toUpperCase() ?? 'UNKNOWN';
  return ['LOW', 'MODERATE', 'HIGH'].contains(risk) ? risk : 'UNKNOWN';
}

Color _colorFor(String risk) {
  switch (risk) {
    case 'HIGH':
      return const Color(0xFFB63524);
    case 'MODERATE':
      return const Color(0xFFB87900);
    case 'LOW':
      return const Color(0xFF278A65);
    default:
      return Colors.grey;
  }
}

String _formatTime(dynamic value) {
  final parsed = DateTime.tryParse(value?.toString() ?? '');
  return parsed == null ? 'Time unavailable' : parsed.toLocal().toString().split('.').first;
}