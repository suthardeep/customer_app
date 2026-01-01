import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class OrderProgressTracker extends StatefulWidget {
  final int progressStep; // 1..4
  final List<String>? labels;
  final Duration phaseDuration;

  const OrderProgressTracker({
    Key? key,
    required this.progressStep,
    this.labels,
    this.phaseDuration = const Duration(milliseconds: 280),
  }) : super(key: key);

  @override
  State<OrderProgressTracker> createState() => _OrderProgressTrackerState();
}

class _OrderProgressTrackerState extends State<OrderProgressTracker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<Animation<double>> _phaseAnims;
  static const int _steps = 4;

  @override
  void initState() {
    super.initState();
    final phases = _steps * 2 - 1;
    final totalDuration = widget.phaseDuration * phases;
    _controller = AnimationController(vsync: this, duration: totalDuration);

    _phaseAnims = List.generate(phases, (i) {
      final begin = i / phases;
      final end = (i + 1) / phases;
      return CurvedAnimation(
        parent: _controller,
        curve: Interval(begin, end, curve: Curves.easeOut),
      );
    });

    final targetPhaseIndex = (widget.progressStep * 2 - 1).clamp(0, phases);
    final target = (targetPhaseIndex / phases);
    if (target <= 0) {
      _controller.value = 0;
    } else {
      // animate up to the required fraction so the tracker fills sequentially
      _controller.animateTo(
        target,
        duration: totalDuration * target,
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _lerp(Color a, Color b, double t) => Color.lerp(a, b, t) ?? a;

  Widget _buildStep(int index, String label) {
    final anim = _phaseAnims[index * 2];
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              final t = anim.value; // 0..1
              final bg = _lerp(AppColors.white, AppColors.success, t);
              final border = _lerp(AppColors.grayAA, Colors.transparent, t);
              final iconOpacity = t;
              // Create a dip-bounce that never exceeds scale = 1.
              // scale(0)=1, dips to ~0.85 at mid animation, returns to 1 at end.
              final curveT = t.clamp(0.0, 1.0);
              final scale = 1 - 0.15 * math.sin(math.pi * curveT);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: border),
                  ),
                  child: Center(
                    child: Opacity(
                      opacity: iconOpacity,
                      child: const Icon(Icons.check, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              final t = anim.value;
              final color = _lerp(AppColors.grayAA, AppColors.black, t);
              final weight = t > 0.5 ? FontWeight.w600 : FontWeight.normal;
              return Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: color, fontWeight: weight),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildConnector(int index) {
    final anim = _phaseAnims[index * 2 + 1];
    return Expanded(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final t = anim.value;
          final color = _lerp(AppColors.borderEE, AppColors.success, t);
          return Container(
            height: 2,
            margin: const EdgeInsets.only(top: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: color,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels ?? ['Packed', 'Shipped', 'Out of Delivery', 'Delivered'];
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 16, right: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStep(0, labels[0]),
          _buildConnector(0),
          _buildStep(1, labels[1]),
          _buildConnector(1),
          _buildStep(2, labels[2]),
          _buildConnector(2),
          _buildStep(3, labels[3]),
        ],
      ),
    );
  }
}
