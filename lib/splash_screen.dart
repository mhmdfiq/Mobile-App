import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class AquaSplashScreen extends StatefulWidget {
  const AquaSplashScreen({super.key, required this.destinationBuilder});

  final WidgetBuilder destinationBuilder;

  @override
  State<AquaSplashScreen> createState() => _AquaSplashScreenState();
}

class _AquaSplashScreenState extends State<AquaSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  late final Animation<double> _wordmarkReveal;
  late final Animation<double> _captionFade;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _openApp();
      });
    _wordmarkReveal = CurvedAnimation(
      parent: _intro,
      curve: const Interval(.08, .72, curve: Curves.easeInOut),
    );
    _captionFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(.55, .78, curve: Curves.easeOut),
    );
    _intro.forward();
  }

  void _openApp() {
    if (!mounted || _leaving) return;
    _leaving = true;
    Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.destinationBuilder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final logoWidth = math.min(constraints.maxWidth * .82, 350.0);

              return Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox.square(
                          dimension: logoWidth,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'Aqua_Predict_logo.png',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),
                              Positioned(
                                top: logoWidth * .738,
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: const ColoredBox(color: Colors.white),
                              ),
                              AnimatedBuilder(
                                animation: _wordmarkReveal,
                                builder: (context, child) => _LeftToRightReveal(
                                  progress: _wordmarkReveal.value,
                                  child: child!,
                                ),
                                child: Image.asset(
                                  'assets/logo_parts/07_wordmark.png',
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        FadeTransition(
                          opacity: _captionFade,
                          child: const Text(
                            'WATER SURGE MONITORING',
                            style: TextStyle(
                              color: Color(0xFF6C8795),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: TextButton(
                      onPressed: _openApp,
                      child: const Text('Skip'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class _LeftToRightReveal extends StatelessWidget {
  const _LeftToRightReveal({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress >= .999) return child;
    final fadeStart = math.max(0.001, progress - .045);
    final fadeEnd = math.max(fadeStart + .001, math.min(1.0, progress + .035));
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: const [
          Colors.white,
          Colors.white,
          Colors.transparent,
          Colors.transparent,
        ],
        stops: [0, fadeStart, fadeEnd, 1],
      ).createShader(bounds),
      child: child,
    );
  }
}
