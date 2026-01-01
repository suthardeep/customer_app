import 'dart:math';

import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:get/get.dart';

class OrderUpdatesSheet extends StatefulWidget {
  final int progressStep; // 1..n
  final List<Map<String, dynamic>>
  updates; // keys: title, subtitle, date, details(List<String>)

  const OrderUpdatesSheet({super.key, required this.progressStep, required this.updates});

  @override
  State<OrderUpdatesSheet> createState() => _OrderUpdatesSheetState();
}

class _OrderUpdatesSheetState extends State<OrderUpdatesSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fillAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fillAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _controller.forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mq = MediaQuery.of(context);
    final totalSteps = max(0, widget.updates.length);
    final progress = totalSteps == 0 ? 0 : min(widget.progressStep, totalSteps);
    final steps = max(0, progress); // show only progressed items
    final visibleUpdates = widget.updates.take(steps).toList();

    // Cap the sheet height to avoid over-expansion on tall lists.
    final double maxHeight = mq.size.height * 0.78;
    final double estimated = 140 + steps * 96;
    final double sheetHeight = min(maxHeight, estimated.toDouble());

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: sheetHeight),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderEE,
                borderRadius: BorderRadius.circular(999),
              ),
            ),

            const SizedBox(height: 12),
            Text(
              'Order Updates',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: steps,
                itemBuilder: (context, i) {
                  final item = visibleUpdates[i];
                  final subtitle = (item['subtitle'] ?? '') as String;
                  final date = (item['date'] ?? '') as String;
                  final details =
                      (item['details'] as List?)?.whereType<String>().toList() ??
                      const [];
                  final isLast = i == steps - 1;
                  final active = progress > 0 ? i <= (progress - 1) : false;

                  const double circleSize = 16;
                  const double timelineWidth = 32;

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: timelineWidth,
                          child: Column(
                            children: [
                              AnimatedBuilder(
                                animation: _fillAnim,
                                builder: (context, _) {
                                  final fill = _fillAnim.value; // 0..1
                                  final nSteps = max(1, steps);
                                  final circleProgress = ((fill * nSteps) - i).clamp(
                                    0.0,
                                    1.0,
                                  );

                                  final Color circleColor = active
                                      ? Color.lerp(
                                          AppColors.grayAA,
                                          AppColors.success,
                                          circleProgress,
                                        )!
                                      : AppColors.grayAA;

                                  final double scale = active
                                      ? 0.7 + (0.3 * circleProgress)
                                      : 1.0;

                                  return Transform.scale(
                                    scale: scale,
                                    child: Container(
                                      width: circleSize,
                                      height: circleSize,
                                      decoration: BoxDecoration(
                                        color: circleColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (!isLast)
                                Expanded(
                                  child: AnimatedBuilder(
                                    animation: _fillAnim,
                                    builder: (context, _) {
                                      final fill = _fillAnim.value; // 0..1
                                      final nConn = max(1, steps - 1);
                                      final start = i / nConn;
                                      final end = (i + 1) / nConn;
                                      final segProgress = ((fill - start) / (end - start))
                                          .clamp(0.0, 1.0);

                                      Color lerpSeg(Color a, Color b) =>
                                          Color.lerp(a, b, segProgress)!;

                                      final bool connectorShouldFill = progress > 0
                                          ? i < (progress - 1)
                                          : false;
                                      final Color color = connectorShouldFill
                                          ? lerpSeg(AppColors.borderEE, AppColors.success)
                                          : AppColors.borderEE;
                                      return Container(width: 2, color: color);
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ).paddingOnly(top: 10),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (item['title'] ?? '') as String,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: AppColors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (subtitle.isNotEmpty)
                                  Text(
                                    subtitle,
                                    style: const TextStyle(
                                      color: AppColors.grayAA,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                if (subtitle.isNotEmpty) const SizedBox(height: 4),
                                if (details.isNotEmpty)
                                  ...details.map((d) {
                                    final bool isDateLine = d.contains(' - ');
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(
                                        d,
                                        style: TextStyle(
                                          color: isDateLine
                                              ? AppColors.grayAA
                                              : AppColors.grey51,
                                          fontSize: 12,
                                          height: 1.35,
                                        ),
                                      ),
                                    );
                                  }),
                                if (date.isNotEmpty)
                                  Text(
                                    date,
                                    style: const TextStyle(
                                      color: AppColors.grayAA,
                                      fontSize: 11,
                                      height: 1.3,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
