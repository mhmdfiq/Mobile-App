import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'app_ui.dart';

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

  Future<List<Object>> _loadData() => Future.wait<Object>([
        AquaPredictApi.getLatest(),
        AquaPredictApi.getHistory(),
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
            return const LoadingPanel(label: 'Loading live warning status…');
          }
          if (snapshot.hasError) {
            return ErrorPanel(
              message: apiErrorMessage(snapshot.error!),
              onRetry: () => _refresh(),
            );
          }

          final latest = snapshot.data![0] as Map<String, dynamic>;
          final history = snapshot.data![1] as List<Map<String, dynamic>>;
          final deviceRisk = normalizedRisk(latest['device_risk']);
          final modelRisk = normalizedRisk(latest['predicted_risk']);
          final updated = latest['timestamp_MYT'];
          final stale = readingIsStale(updated);
          final elevated = deviceRisk == 'HIGH' || deviceRisk == 'MODERATE';
          final events = history
              .where((row) =>
                  _isElevated(row['device_risk']) ||
                  _isElevated(row['predicted_risk']))
              .toList()
              .reversed
              .take(5)
              .toList();

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                PageHeading(
                  title: '⚠️ Warning Notification',
                  subtitle: stale
                      ? 'Last sensor update · ${formatTimestamp(updated)}'
                      : 'Latest risk from the monitoring system',
                ),
                const SizedBox(height: 10),
                if (stale)
                  const NoticeBox(
                    title: 'Reading is out of date',
                    message:
                        'Check current conditions and follow local safety notices before heading out.',
                    icon: Icons.schedule_rounded,
                    warning: true,
                  ),
                if (stale) const SizedBox(height: 7),
                _ReferenceWarningItem(
                  icon: Icons.water,
                  title: 
                      'Avoid the waterline',
                  subtitle: stale
                      ? 'Latest sensor reading is stale'
                      : elevated
                          ? 'Immediate action · Device $deviceRisk'
                          : 'Device risk $deviceRisk · Model $modelRisk',
                  tags: [
                    if (elevated) 'High Risk' else 'Sensor status',
                    if (elevated) 'No Swimming' else 'Use local guidance',
                  ],
                  body: elevated
                      ? 'Stay away from shore edges and low-lying areas. Do not enter the water during a risk alert.'
                      : 'Conditions can change quickly. Re-check the alarm and follow posted signs before heading out.',
                  checked: !elevated && !stale,
                ),
                _ReferenceWarningItem(
                  icon: Icons.update_rounded,
                  title: 'Check before heading out',
                  subtitle: 'Updated ${formatTimestamp(updated)}',
                  tags: [
                    'Device $deviceRisk',
                    'Model $modelRisk',
                  ],
                  body:
                      'Device warnings and model assessments are separate readings.',
                  checked: true,
                ),
                const SizedBox(height: 20),
                const SectionLabel(title: 'Quick Safety Checks'),
                const SizedBox(height: 9),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SafetyCheck(
                        icon: Icons.water_drop, label: 'Water turbulence'),
                    _SafetyCheck(
                        icon: Icons.cloud, label: 'Weather-driven surges'),
                    _SafetyCheck(
                        icon: Icons.backpack, label: 'Wear safety gear'),
                    _SafetyCheck(icon: Icons.people, label: 'Go with a buddy'),
                  ],
                ),
                const SizedBox(height: 20),
                const SectionLabel(
                  title: 'Safety Instructions',
                  subtitle: 'Simple steps to stay safe',
                ),
                const SizedBox(height: 4),
                const _InstructionRow(
                  icon: Icons.block,
                  title: 'Do not enter the water',
                  subtitle: 'During High Risk Alerts',
                  body:
                      'Avoid rivers, streams, and shoreline areas. Strong currents can shift suddenly.',
                ),
                const _InstructionRow(
                  icon: Icons.terrain,
                  title: 'Move to higher ground',
                  subtitle: 'If water levels rise',
                  body:
                      'Head away from low-lying banks and downstream areas. Watch for sudden changes.',
                ),
                const _InstructionRow(
                  icon: Icons.directions,
                  title: 'Follow posted guidance',
                  subtitle: 'On-site signs',
                  body:
                      'Local signage and staff instructions should guide decisions at the site.',
                ),
                if (events.isNotEmpty) ...[
                  const SizedBox(height: 19),
                  SectionLabel(
                      title: 'Recent elevated readings',
                      subtitle: '${events.length} from Firebase history'),
                  const SizedBox(height: 6),
                  for (final row in events) _HistoryItem(row: row),
                ],
                const SizedBox(height: 10),
                const Text(
                  'App readings do not replace official alerts or local emergency guidance.',
                  style: TextStyle(color: aquaMuted, fontSize: 10, height: 1.4),
                ),
              ],
            ),
          );
        },
      );
}

class _ReferenceWarningItem extends StatelessWidget {
  const _ReferenceWarningItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.body,
    required this.checked,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> tags;
  final String body;
  final bool checked;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: aquaLine)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              color: const Color(0xFFF1F2F3),
              child: Icon(icon, color: aquaBlue, size: 26),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(color: aquaMuted, fontSize: 11)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final tag in tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 3),
                          color: const Color(0xFFF0F1F2),
                          child: Text(tag,
                              style:
                                  const TextStyle(fontSize: 9, color: aquaInk)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(body,
                      style: const TextStyle(fontSize: 11, height: 1.35)),
                  const SizedBox(height: 5),
                  Icon(
                    checked ? Icons.check_circle : Icons.sos,
                    color: checked
                        ? const Color(0xFF39A951)
                        : const Color(0xFFD93025),
                    size: 17,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SafetyCheck extends StatelessWidget {
  const _SafetyCheck({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: (MediaQuery.sizeOf(context).width - 42) / 2,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE1E4E6)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(icon, color: aquaBlue, size: 20),
              const SizedBox(width: 7),
              Expanded(
                child: Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      );
}

class _InstructionRow extends StatelessWidget {
  const _InstructionRow(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.body});

  final IconData icon;
  final String title;
  final String subtitle;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: aquaLine))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                width: 64,
                height: 64,
                color: const Color(0xFFF1F2F3),
                child: Icon(icon, color: aquaMuted, size: 25)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(color: aquaMuted, fontSize: 11)),
                  const SizedBox(height: 5),
                  Text(body,
                      style: const TextStyle(fontSize: 11, height: 1.35)),
                  const SizedBox(height: 4),
                  const Icon(Icons.sos, color: Color(0xFFD93025), size: 16),
                ],
              ),
            ),
          ],
        ),
      );
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({required this.row});

  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.history, color: aquaBlue, size: 20),
        title: Text(
          'Device ${normalizedRisk(row['device_risk'])} · Model ${normalizedRisk(row['predicted_risk'])}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${formatNumber(row['water_level'], decimals: 2)} cm · ${formatTimestamp(row['timestamp_MYT'])}',
          style: const TextStyle(fontSize: 10),
        ),
      );
}

bool _isElevated(dynamic value) =>
    const {'MODERATE', 'HIGH'}.contains(normalizedRisk(value));
