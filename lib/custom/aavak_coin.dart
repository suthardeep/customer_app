import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AavakCoin extends StatelessWidget {
  final double size;
  const AavakCoin({super.key, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AssetConst.aavakCoinProduct,
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) => Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: AppColors.amber,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withAlphaOpacity(0.2),
              blurRadius: 1,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Icon(
          Icons.currency_rupee_rounded,
          size: size * 0.7,
          color: AppColors.white,
        ),
      ),
    );
  }
}
