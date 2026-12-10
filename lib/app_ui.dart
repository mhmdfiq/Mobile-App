import 'package:material_ui/material_ui.dart';

const aquaNavy = Color(0xFF12334A);
const aquaBlue = Color(0xFF087EA4);
const aquaTeal = Color(0xFF168A85);
const aquaInk = Color(0xFF183343);
const aquaMuted = Color(0xFF71828D);
const aquaCanvas = Color(0xFFF4F8F9);
const aquaLine = Color(0xFFE5ECEF);

ThemeData buildAquaTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: aquaBlue,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 58,
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Colors.transparent,
        height: 66,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            )),
      ),
      fontFamily: 'Roboto',
    );

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
  });

  final String title;
  final String subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFE3F3F7),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: aquaBlue, size: 23),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: aquaNavy,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: aquaMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      );
}

class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: aquaNavy,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle!,
                style: const TextStyle(color: aquaMuted, fontSize: 12)),
          ],
        ],
      );
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(12)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: const Color(0xFFE1E4E6)),
        ),
        child: child,
      );
}

class RiskBadge extends StatelessWidget {
  const RiskBadge({super.key, required this.risk, this.compact = false});

  final String risk;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = riskColor(risk);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .11),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        risk,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: compact ? 10 : 12,
          letterSpacing: .3,
        ),
      ),
    );
  }
}

class MetricRow extends StatelessWidget {
  const MetricRow({
    super.key,
    required this.icon,
    required this.title,
    required this.state,
    required this.value,
    this.detail,
    this.tint = const Color(0xFFE3F3F7),
    this.showTrend = true,
  });

  final IconData icon;
  final String title;
  final String state;
  final String value;
  final String? detail;
  final Color tint;
  final bool showTrend;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: Icon(icon, color: aquaBlue, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: aquaInk,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  const SizedBox(height: 3),
                  Text(state,
                      style: const TextStyle(color: aquaMuted, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    value,
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: aquaInk,
                        fontWeight: FontWeight.w800,
                        fontSize: 13),
                  ),
                  if (detail != null && detail!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      detail!,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: aquaMuted, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            if (showTrend) ...[
              const SizedBox(width: 6),
              const Icon(Icons.bar_chart, color: aquaTeal, size: 20),
            ],
          ],
        ),
      );
}

class SourceNote extends StatelessWidget {
  const SourceNote({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: aquaMuted),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontSize: 11, color: aquaMuted)),
        ],
      );
}

class NoticeBox extends StatelessWidget {
  const NoticeBox({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.info_outline,
    this.warning = false,
  });

  final String title;
  final String message;
  final IconData icon;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final color = warning ? const Color(0xFF9A5A08) : aquaBlue;
    final background =
        warning ? const Color(0xFFFFF4DF) : const Color(0xFFE9F5F8);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 13)),
                const SizedBox(height: 4),
                Text(message,
                    style: const TextStyle(
                        color: aquaInk, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LoadingPanel extends StatelessWidget {
  const LoadingPanel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 14),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: aquaMuted)),
            ],
          ),
        ),
      );
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SurfaceCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 38, color: aquaBlue),
                const SizedBox(height: 10),
                const Text('Can’t reach AquaPredict',
                    style: TextStyle(
                        color: aquaNavy,
                        fontWeight: FontWeight.w800,
                        fontSize: 17)),
                const SizedBox(height: 6),
                Text(message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: aquaMuted, height: 1.4)),
                const SizedBox(height: 14),
                FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again')),
              ],
            ),
          ),
        ),
      );
}

double? numberValue(dynamic value) => double.tryParse(value?.toString() ?? '');

String formatNumber(dynamic value, {int decimals = 1}) {
  final number = numberValue(value);
  if (number == null) return '—';
  final formatted = number.toStringAsFixed(decimals);
  return formatted.endsWith('.0')
      ? formatted.substring(0, formatted.length - 2)
      : formatted;
}

String normalizedRisk(dynamic value) {
  final risk = value?.toString().trim().toUpperCase() ?? '';
  return const {'LOW', 'MODERATE', 'HIGH'}.contains(risk) ? risk : 'UNKNOWN';
}

Color riskColor(String risk) => switch (normalizedRisk(risk)) {
      'LOW' => const Color(0xFF278A65),
      'MODERATE' => const Color(0xFFB87900),
      'HIGH' => const Color(0xFFB63524),
      _ => aquaMuted,
    };

DateTime? readingTime(dynamic value) =>
    DateTime.tryParse(value?.toString() ?? '')?.toLocal();

String formatTimestamp(dynamic value) {
  final date = readingTime(value);
  if (date == null) return 'Time unavailable';
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} · $hour:$minute';
}

bool readingIsStale(dynamic value,
    {Duration maxAge = const Duration(minutes: 30)}) {
  final date = readingTime(value);
  return date == null || DateTime.now().difference(date) > maxAge;
}

IconData weatherIcon(dynamic description) {
  final value = description?.toString().toLowerCase() ?? '';
  if (value.contains('thunder')) return Icons.thunderstorm_rounded;
  if (value.contains('rain') || value.contains('drizzle')) {
    return Icons.water_drop_rounded;
  }
  if (value.contains('snow')) return Icons.ac_unit_rounded;
  if (value.contains('clear')) return Icons.wb_sunny_rounded;
  if (value.contains('mist') || value.contains('fog')) return Icons.foggy;
  return Icons.cloud_rounded;
}

String apiErrorMessage(Object error) {
  final message = error.toString().replaceFirst('Exception: ', '').trim();
  return message.isEmpty ? 'Check your connection and try again.' : message;
}
