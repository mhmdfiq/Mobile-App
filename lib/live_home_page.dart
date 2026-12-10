import 'package:material_ui/material_ui.dart';

import 'api_service.dart';
import 'app_ui.dart';

class LiveHomePage extends StatefulWidget {
  const LiveHomePage({super.key});

  @override
  State<LiveHomePage> createState() => _LiveHomePageState();
}

class _LiveHomePageState extends State<LiveHomePage> {
  late Future<Map<String, dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<Map<String, dynamic>> _loadData() => AquaPredictApi.getLatest();

  Future<void> _refresh() async {
    final next = _loadData();
    setState(() => _dataFuture = next);
    try {
      await next;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingPanel(label: 'Loading the latest area status…');
          }
          if (snapshot.hasError) {
            return ErrorPanel(
              message: apiErrorMessage(snapshot.error!),
              onRetry: () => _refresh(),
            );
          }

          final latest = snapshot.data!;
          final deviceRisk = normalizedRisk(latest['device_risk']);
          final modelRisk = normalizedRisk(latest['predicted_risk']);
          final updated = latest['timestamp_MYT'];
          final level = numberValue(latest['water_level']);
          final stale = readingIsStale(updated);
          final invalidLevel = level != null && level < 0;
          final riskColor =
              riskColorForStatus(deviceRisk, stale || invalidLevel);

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                PageHeading(
                  title: 'Current Area Status',
                  subtitle: stale
                      ? 'Last sensor update · ${formatTimestamp(updated)}'
                      : 'Updated ${formatTimestamp(updated)}',
                ),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatusPill(
                        text: stale
                            ? 'Sensor update is stale'
                            : invalidLevel
                                ? 'Check sensor reading'
                                : '${deviceRisk == 'UNKNOWN' ? 'Risk status' : deviceRisk} · Firebase reading',
                        color: riskColor,
                      ),
                      const SizedBox(height: 9),
                      _RiverBanner(
                        level: latest['water_level'],
                        risk: stale || invalidLevel ? 'CHECK DATA' : deviceRisk,
                      ),
                      const SizedBox(height: 11),
                      const Text('Park Status',
                          style: TextStyle(fontSize: 12, color: aquaMuted)),
                      const SizedBox(height: 2),
                      Text(
                        stale || invalidLevel
                            ? 'Current status cannot be confirmed'
                            : _areaStatus(deviceRisk),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: aquaInk),
                      ),
                      const SizedBox(height: 4),
                      const Row(children: [
                        Icon(Icons.location_on, color: aquaBlue, size: 16),
                        SizedBox(width: 3),
                        Text('Taman Rimba Templer · Rawang',
                            style: TextStyle(color: aquaMuted, fontSize: 11)),
                      ]),
                    ],
                  ),
                ),
                if (stale || invalidLevel) ...[
                  const SizedBox(height: 8),
                  NoticeBox(
                    title: stale
                        ? 'Data may not be current'
                        : 'Sensor value needs review',
                    message: stale
                        ? 'The reading is over 30 minutes old. Check local notices before relying on the reported risk.'
                        : 'The API returned a negative water level. The app displays the value as received.',
                    icon: Icons.warning_amber_rounded,
                    warning: true,
                  ),
                ],
                const SizedBox(height: 18),
                const PageHeading(
                  title: 'Water Surge Risk',
                  subtitle: 'Assessment from the latest sensor reading',
                ),
                const SizedBox(height: 9),
                SurfaceCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
                        child: _StatusPill(
                          text: stale || invalidLevel
                              ? 'Verify sensor before acting'
                              : _riskInstruction(deviceRisk),
                          color: stale || invalidLevel
                              ? const Color(0xFFAE7600)
                              : riskColor,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: _RiskMeter(),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: aquaLine)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Surge Risk Level',
                                style:
                                    TextStyle(fontSize: 11, color: aquaMuted)),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                RiskBadge(risk: deviceRisk),
                                const SizedBox(width: 8),
                                Text('Model: $modelRisk',
                                    style: const TextStyle(
                                        color: aquaInk,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Water level: ${formatNumber(latest['water_level'], decimals: 2)} cm · Rise: ${formatNumber(latest['rate_of_rise'], decimals: 2)} cm/min',
                              style: const TextStyle(
                                  color: aquaMuted, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _RiverBanner extends StatelessWidget {
  const _RiverBanner({required this.level, required this.risk});

  final dynamic level;
  final String risk;

  @override
  Widget build(BuildContext context) => Container(
        height: 172,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF3F5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              bottom: -36,
              child: Icon(Icons.waves_rounded,
                  size: 190, color: aquaBlue.withValues(alpha: .12)),
            ),
            const Positioned(
              left: 13,
              top: 12,
              child: Icon(Icons.water, size: 23, color: aquaBlue),
            ),
            Align(
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    risk == 'HIGH'
                        ? Icons.warning_amber_rounded
                        : risk == 'LOW'
                            ? Icons.check_circle_outline
                            : Icons.sensors_off_outlined,
                    color: risk == 'HIGH'
                        ? const Color(0xFFB63524)
                        : risk == 'LOW'
                            ? const Color(0xFF278A65)
                            : const Color(0xFFAE7600),
                    size: 29,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    risk == 'CHECK DATA'
                        ? 'Check the latest sensor reading'
                        : 'River conditions · $risk risk',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: aquaNavy,
                        fontWeight: FontWeight.w800,
                        fontSize: 15),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Water level ${formatNumber(level, decimals: 2)} cm',
                    style: const TextStyle(color: aquaMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _RiskMeter extends StatelessWidget {
  const _RiskMeter();

  @override
  Widget build(BuildContext context) => const Column(
        children: [
          Row(children: [
            _RiskSegment(color: Color(0xFF4A9C70)),
            SizedBox(width: 3),
            _RiskSegment(color: Color(0xFFE5B044)),
            SizedBox(width: 3),
            _RiskSegment(color: Color(0xFFD9534F)),
          ]),
          SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Low', style: TextStyle(color: aquaMuted, fontSize: 9)),
              Text('Moderate', style: TextStyle(color: aquaMuted, fontSize: 9)),
              Text('High', style: TextStyle(color: aquaMuted, fontSize: 9)),
            ],
          ),
        ],
      );
}

class _RiskSegment extends StatelessWidget {
  const _RiskSegment({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 10, fontWeight: FontWeight.w700)),
      );
}

Color riskColorForStatus(String risk, bool needsReview) =>
    needsReview ? const Color(0xFFAE7600) : riskColor(risk);

String _areaStatus(String risk) => switch (risk) {
      'HIGH' => 'High risk · use caution',
      'MODERATE' => 'Moderate risk · stay alert',
      'LOW' => 'No elevated device warning',
      _ => 'Risk status unavailable',
    };

String _riskInstruction(String risk) => switch (risk) {
      'HIGH' => 'Take immediate precautions',
      'MODERATE' => 'Use extra care',
      'LOW' => 'Continue to monitor conditions',
      _ => 'Risk level unavailable',
    };
