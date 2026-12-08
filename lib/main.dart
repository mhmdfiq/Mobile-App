import 'package:material_ui/material_ui.dart';
import 'live_home_page.dart';
import 'live_condition_page.dart';
import 'live_warning_page.dart';


void main() => runApp(const AquaPredictApp());

const Color navy = Color(0xFF12334A);
const Color blue = Color(0xFF087EA4);
const Color paleBlue = Color(0xFFEAF6FA);
const Color ink = Color(0xFF172B38);
const Color muted = Color(0xFF73838D);

class AquaPredictApp extends StatelessWidget {
  const AquaPredictApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'AquaPredict',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF7FAFB),
          colorScheme:
              ColorScheme.fromSeed(seedColor: blue, surface: Colors.white),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: navy,
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
                color: navy, fontSize: 20, fontWeight: FontWeight.w800),
          ),
          fontFamily: 'Roboto',
        ),
        home: const MainShell(),
      );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  static const pages = [
    LiveHomePage(),
    LiveWarningsPage(),
    LiveConditionsPage(),
    MapPage()
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('AquaPredict')),
        body: IndexedStack(index: selected, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: (value) => setState(() => selected = value),
          backgroundColor: Colors.white,
          indicatorColor: paleBlue,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.warning_amber_outlined),
                selectedIcon: Icon(Icons.warning_amber),
                label: 'Warnings'),
            NavigationDestination(
                icon: Icon(Icons.water_drop_outlined),
                selectedIcon: Icon(Icons.water_drop),
                label: 'Conditions'),
            NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map),
                label: 'Map'),
          ],
        ),
      );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        children: [
          const SectionHeading(
              title: 'Current Area Status', subtitle: 'Updated just now'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StatusPill(
                        icon: Icons.warning_amber_rounded,
                        text: 'Use extra care',
                        color: Color(0xFFFFF2D5),
                        inkColor: Color(0xFF8A5A00)),
                    const SizedBox(height: 12),
                    Container(
                      height: 158,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFDDF4F5),
                              Color(0xFF9FD8DD),
                              Color(0xFF58AFBF)
                            ]),
                      ),
                      child: Stack(children: [
                        Positioned(
                            right: -12,
                            bottom: 8,
                            child: Icon(Icons.waves,
                                size: 165,
                                color: Colors.white.withValues(alpha: .28))),
                        const Positioned(
                            left: 16,
                            top: 16,
                            child: Icon(Icons.water,
                                size: 32, color: Colors.white)),
                        const Align(
                            alignment: Alignment.center,
                            child: Text(
                                'Riverside conditions\nneed extra attention',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: navy,
                                    height: 1.35))),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    const Text('Park Status',
                        style: TextStyle(fontSize: 12, color: muted)),
                    const SizedBox(height: 3),
                    const Text('Open with caution',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: ink)),
                    const SizedBox(height: 5),
                    const Row(children: [
                      Icon(Icons.location_on, color: blue, size: 17),
                      SizedBox(width: 3),
                      Text('Riverside Park',
                          style: TextStyle(color: muted, fontSize: 12))
                    ]),
                  ]),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeading(
              title: 'Water Surge Risk',
              subtitle: 'Forecast for the next 2–3 hours'),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusPill(
                        icon: Icons.do_not_disturb_on,
                        text: 'Take immediate precautions',
                        color: Color(0xFFFFE6E1),
                        inkColor: Color(0xFFB63524)),
                    SizedBox(height: 12),
                    RiskMeter(),
                    SizedBox(height: 12),
                    Text('Surge Risk Level',
                        style: TextStyle(fontSize: 12, color: muted)),
                    SizedBox(height: 3),
                    Text('High',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: Color(0xFFB63524))),
                    SizedBox(height: 7),
                    Row(children: [
                      Text('🚨', style: TextStyle(fontSize: 18)),
                      SizedBox(width: 8),
                      Icon(Icons.speed, color: muted, size: 19)
                    ]),
                  ]),
            ),
          ),
        ],
      );
}

class ConditionsPage extends StatelessWidget {
  const ConditionsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        children: const [
          SectionHeading(
              title: 'Current Water Conditions',
              subtitle: 'Real-time sensor readings'),
          SizedBox(height: 8),
          MetricTile(
              icon: Icons.water,
              title: 'Water Level',
              state: 'Rising',
              value: '+0.8 m',
              detail: 'last 30 min',
              color: Color(0xFFE4F3FA)),
          MetricTile(
              icon: Icons.waves,
              title: 'Flow Rate',
              state: 'Elevated',
              value: '1.6× typical',
              color: Color(0xFFE8F4EC)),
          MetricTile(
              icon: Icons.blur_on,
              title: 'Turbidity',
              state: 'High',
              value: 'Poor visibility',
              color: Color(0xFFF1ECFA)),
          MetricTile(
              icon: Icons.thermostat,
              title: 'Temperature',
              state: 'Cold risk',
              value: '12°C',
              color: Color(0xFFEAF2FA)),
          SizedBox(height: 32),
          SectionHeading(
              title: 'Weather Information',
              subtitle: 'Short-term impacts on surges'),
          SizedBox(height: 8),
          MetricTile(
              icon: Icons.cloud,
              title: 'Precipitation',
              state: 'Ongoing showers',
              value: '20–40% chance',
              detail: 'next 1 hr',
              color: Color(0xFFFFF4DB)),
          MetricTile(
              icon: Icons.air,
              title: 'Wind',
              state: 'Breezy',
              value: '12 km/h',
              detail: 'gusts up to 22 km/h',
              color: Color(0xFFE8F0F8)),
          MetricTile(
              icon: Icons.thunderstorm,
              title: 'Storm Risk',
              state: 'Elevated',
              value: 'Thunderstorms',
              detail: 'possible tonight',
              color: Color(0xFFF0EBF8)),
          SizedBox(height: 14),
          Text('Sensor data updated just now',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 12)),
        ],
      );
}

class WarningsPage extends StatelessWidget {
  const WarningsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        children: const [
          SectionHeading(
              title: '⚠️ Warning Notification',
              subtitle: 'Auto-delivered due to high-risk conditions'),
          SizedBox(height: 14),
          WarningItem(
              icon: Icons.water,
              title: 'Avoid the waterline',
              subtitle: 'Immediate action',
              tags: ['High Risk', 'No Swimming'],
              body:
                  'Stay away from shore edges and low-lying areas. Do not enter water during surge alerts.'),
          WarningItem(
              icon: Icons.update,
              title: 'Check before heading out',
              subtitle: 'Next update in ~20 minutes',
              tags: ['Updates Available'],
              body:
                  'Conditions may change quickly. Re-check risk level in the app or follow posted signage.'),
          SizedBox(height: 22),
          Text('Quick Safety Checks',
              style: TextStyle(
                  fontWeight: FontWeight.w800, color: navy, fontSize: 18)),
          SizedBox(height: 11),
          Wrap(spacing: 10, runSpacing: 10, children: [
            CheckChip(icon: Icons.water_drop, text: 'Water turbulence'),
            CheckChip(icon: Icons.cloud, text: 'Weather-driven surges'),
            CheckChip(icon: Icons.backpack, text: 'Wear proper safety gear'),
            CheckChip(icon: Icons.people, text: 'Go with a buddy'),
          ]),
          SizedBox(height: 24),
          Text('Safety Instructions',
              style: TextStyle(
                  fontWeight: FontWeight.w800, color: navy, fontSize: 18)),
          SizedBox(height: 8),
          SafetyInstruction(
              icon: Icons.block,
              title: 'Do not enter the water',
              subtitle: 'During High Risk Alerts',
              body:
                  'Avoid rivers, streams, and shoreline areas. Strong currents can shift suddenly.'),
          SafetyInstruction(
              icon: Icons.terrain,
              title: 'Move to higher ground',
              subtitle: 'If water levels rise',
              body:
                  'Head away from low-lying banks and downstream areas. Watch for sudden changes.'),
          SafetyInstruction(
              icon: Icons.directions,
              title: 'Follow posted guidance',
              subtitle: 'On-site signs',
              body:
                  'Local signage and staff instructions override app guidance when they conflict.'),
        ],
      );
}

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SectionHeading(
              title: 'Nearby Safety Map',
              subtitle: 'Safe viewing points and exit routes'),
          const SizedBox(height: 14),
          SizedBox(
            height: 390,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(fit: StackFit.expand, children: [
                const CustomPaint(painter: MapPainter()),
                Positioned(
                  left: 18,
                  top: 18,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Color(0x1A000000), blurRadius: 8),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.my_location, size: 16, color: blue),
                        SizedBox(width: 7),
                        Text('Riverside Park',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, color: navy)),
                      ],
                    ),
                  ),
                ),
                const Positioned(
                    left: 90,
                    top: 132,
                    child: MapPin(
                        label: 'You are here',
                        color: blue,
                        icon: Icons.person_pin_circle)),
                const Positioned(
                    right: 24,
                    bottom: 96,
                    child: MapPin(
                        label: 'Safe exit',
                        color: Color(0xFF278A65),
                        icon: Icons.exit_to_app)),
                Positioned(
                  left: 15,
                  right: 15,
                  bottom: 15,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .96),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: blue),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Nearest safe viewing / exit routes',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, color: navy),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          const InfoBanner(
              icon: Icons.directions_walk,
              title: 'Plan your exit',
              body:
                  'Use marked paths and move away from the riverbank if an alert is issued.'),
        ],
      );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(
      {super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800, color: navy)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(fontSize: 13, color: muted))
      ]);
}

class StatusPill extends StatelessWidget {
  const StatusPill(
      {super.key,
      required this.icon,
      required this.text,
      required this.color,
      required this.inkColor});
  final IconData icon;
  final String text;
  final Color color;
  final Color inkColor;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: inkColor),
        const SizedBox(width: 5),
        Text(text,
            style: TextStyle(
                fontWeight: FontWeight.w700, color: inkColor, fontSize: 12))
      ]));
}

class RiskMeter extends StatelessWidget {
  const RiskMeter({super.key});
  @override
  Widget build(BuildContext context) => Container(
        height: 146,
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: const Color(0xFFF5F8F9),
            borderRadius: BorderRadius.circular(14)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.speed, color: Color(0xFFB63524), size: 35),
          const SizedBox(height: 11),
          ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: const Row(children: [
                Expanded(
                    child: ColoredBox(
                        color: Color(0xFF46A878), child: SizedBox(height: 13))),
                Expanded(
                    child: ColoredBox(
                        color: Color(0xFFF0B544), child: SizedBox(height: 13))),
                Expanded(
                    child: ColoredBox(
                        color: Color(0xFFD9534F), child: SizedBox(height: 13)))
              ])),
          const SizedBox(height: 7),
          const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Low', style: TextStyle(color: muted, fontSize: 11)),
                Text('Medium', style: TextStyle(color: muted, fontSize: 11)),
                Text('High', style: TextStyle(color: muted, fontSize: 11))
              ]),
        ]),
      );
}

class MetricTile extends StatelessWidget {
  const MetricTile(
      {super.key,
      required this.icon,
      required this.title,
      required this.state,
      required this.value,
      this.detail = '',
      required this.color});
  final IconData icon;
  final String title, state, value, detail;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE8EEF0)))),
        child: Row(children: [
          Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: blue, size: 21)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: ink, fontSize: 14)),
                const SizedBox(height: 3),
                Text(state, style: const TextStyle(color: muted, fontSize: 12))
              ])),
          const SizedBox(width: 8),
          Expanded(
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: ink, fontSize: 13)),
            if (detail.isNotEmpty)
              Text(detail,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontSize: 11, color: muted))
          ])),
          const SizedBox(width: 8),
          SizedBox(
              width: 22,
              child:
                  Icon(Icons.bar_chart, color: Colors.teal.shade600, size: 22)),
        ]),
      );
}

class WarningItem extends StatelessWidget {
  const WarningItem(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle,
      required this.tags,
      required this.body});
  final IconData icon;
  final String title, subtitle, body;
  final List<String> tags;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE4EAED)))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              width: 66,
              height: 72,
              decoration: BoxDecoration(
                  color: paleBlue, borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, size: 29, color: blue)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: ink, fontSize: 15)),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: const TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: tags
                        .map((tag) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 4),
                            decoration: BoxDecoration(
                                color: const Color(0xFFF0F3F4),
                                borderRadius: BorderRadius.circular(5)),
                            child: Text(tag,
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: ink))))
                        .toList()),
                const SizedBox(height: 7),
                Text(body,
                    style: const TextStyle(
                        color: ink, fontSize: 12, height: 1.45)),
              ])),
        ]),
      );
}

class SafetyInstruction extends StatelessWidget {
  const SafetyInstruction(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle,
      required this.body});
  final IconData icon;
  final String title, subtitle, body;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE4EAED)))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
                color: paleBlue, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: blue, size: 27)),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: ink, fontSize: 15)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 7),
          Text(body,
              style: const TextStyle(color: ink, fontSize: 12, height: 1.45))
        ]))
      ]));
}

class CheckChip extends StatelessWidget {
  const CheckChip({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: (MediaQuery.sizeOf(context).width - 46) / 2,
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE4EAED)),
              borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Icon(icon, color: blue, size: 20),
            const SizedBox(width: 8),
            Expanded(
                child: Text(text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: ink, fontSize: 11, fontWeight: FontWeight.w700)))
          ])));
}

class InfoBanner extends StatelessWidget {
  const InfoBanner(
      {super.key, required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title, body;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: paleBlue, borderRadius: BorderRadius.circular(15)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: blue),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(color: navy, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(body,
              style: const TextStyle(color: ink, height: 1.4, fontSize: 12))
        ]))
      ]));
}

class MapPin extends StatelessWidget {
  const MapPin(
      {super.key,
      required this.label,
      required this.color,
      required this.icon});
  final String label;
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 38),
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w700, color: navy)))
      ]);
}

class MapPainter extends CustomPainter {
  const MapPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = const Color(0xFFEAF0EF));
    final water = Path()
      ..moveTo(size.width, size.height * .26)
      ..cubicTo(size.width * .75, size.height * .38, size.width * .95,
          size.height * .57, size.width * .64, size.height * .68)
      ..cubicTo(size.width * .4, size.height * .76, size.width * .52,
          size.height * .9, size.width * .1, size.height);
    canvas.drawPath(
        water,
        Paint()
          ..color = const Color(0xFFBCE5E9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 58
          ..strokeCap = StrokeCap.round);
    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    for (final path in [
      Path()
        ..moveTo(-10, size.height * .2)
        ..lineTo(size.width * .45, size.height * .2)
        ..lineTo(size.width * .95, size.height * .06),
      Path()
        ..moveTo(size.width * .16, -10)
        ..lineTo(size.width * .3, size.height * .38)
        ..lineTo(size.width * .8, size.height * .95),
      Path()
        ..moveTo(-10, size.height * .65)
        ..lineTo(size.width * .44, size.height * .45)
        ..lineTo(size.width + 10, size.height * .55),
      Path()
        ..moveTo(size.width * .75, -10)
        ..lineTo(size.width * .56, size.height * .34)
        ..lineTo(size.width * .03, size.height * .9),
    ]) {
      canvas.drawPath(path, road);
    }
    final park = Paint()..color = const Color(0xFFD4EACF);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * .08, size.height * .48, size.width * .32,
                size.height * .2),
            const Radius.circular(20)),
        park);
    final smallRoad = Paint()
      ..color = const Color(0xFFD4DCDD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < 8; i++) {
      final y = size.height * (.12 + i * .105);
      canvas.drawLine(Offset(0, y),
          Offset(size.width, y + (i.isEven ? 32 : -20)), smallRoad);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
