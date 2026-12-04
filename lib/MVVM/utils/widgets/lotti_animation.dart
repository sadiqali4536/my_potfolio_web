import 'dart:math' as math;
import 'package:flutter/material.dart';

class CodewayLoadingScreen extends StatefulWidget {
  const CodewayLoadingScreen({super.key});

  @override
  State<CodewayLoadingScreen> createState() => _CodewayLoadingScreenState();
}

class _CodewayLoadingScreenState extends State<CodewayLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const Color _activeBlue = Color(0xFF1685E8);
  static const Color _inactiveLightBlue = Color(0xFFD6EBFC);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _dotIntensity(int index, double t) {
    final shifted = (t - (index * 0.16)) % 1.0;
    // Smooth half-sine pulse across the first 60% of the cycle
    if (shifted < 0.6) {
      return math.sin((shifted / 0.6) * math.pi);
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(4, (index) {
                final intensity = _dotIntensity(index, _controller.value);
                final scale = 0.85 + (0.30 * intensity);
                final color = Color.lerp(
                  _inactiveLightBlue,
                  _activeBlue,
                  intensity,
                )!;
                return Padding(
                  padding: EdgeInsets.only(right: index == 3 ? 0 : 10),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
