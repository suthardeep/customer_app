import 'package:flutter/material.dart';
import 'package:aavak_egs/custom/aavak_coin.dart';

class CoinBalanceBadge extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final double coinSize;
  final double borderWidth;
  final bool showGoldenBottom;

  const CoinBalanceBadge({
    super.key,
    required this.label,
    this.onTap,
    this.coinSize = 36,
    this.borderWidth = 1,
    this.showGoldenBottom = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = Colors.grey.shade300;
    final child = Stack(
      clipBehavior: Clip.none,
      children: [
        Center(
          child: Container(
            height: coinSize,
            width: coinSize,
            padding: EdgeInsets.all(coinSize * 0.1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: AavakCoin(size: coinSize * 0.6),
          ),
        ),
        Positioned(
          bottom: showGoldenBottom ? -5 : 0,
          left: 0,
          right: 0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: showGoldenBottom
                    ? BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xffF5EE80), Color(0xffD6AF28)],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Color(0xffA48635), width: borderWidth),
                      )
                    : BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: borderColor, width: borderWidth),
                      ),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: child);
  }
}
