import 'dart:ui';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FrostedBottomBarItem {
  final IconData icon;
  final String iconSvg;
  final IconData? activeIcon;
  final String label;
  final int? badge;
  final Widget Function(BuildContext, bool)? customIconBuilder;

  const FrostedBottomBarItem({
    required this.icon,
    required this.label,
    this.iconSvg = '',
    this.activeIcon,
    this.badge,
    this.customIconBuilder,
  });
}

class FrostedBottomBar extends StatelessWidget {
  final List<FrostedBottomBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color activeColor;
  final Color inactiveColor;
  final Color backgroundColor;
  final double? height;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final double blurSigma;

  const FrostedBottomBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.activeColor = AppColors.brandPrimary,
    this.inactiveColor = const Color(0xFF8E8E93),
    this.backgroundColor = AppColors.lightSurface,
    this.height,
    this.margin = const EdgeInsets.fromLTRB(12, 0, 12, 12),
    this.borderRadius = 32,
    this.blurSigma = 15,
  }) : assert(items.length >= 2, 'At least 2 items are required.');

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double barH = height ?? 60.0;
    final double bottomSafe = media.padding.bottom * 0.4;

    return SafeArea(
      top: false,
      child: Padding(
        padding: margin.add(EdgeInsets.only(bottom: bottomSafe)),
        child: SizedBox(
          height: barH,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: Container(
                decoration: BoxDecoration(
                  color: backgroundColor.withAlphaOpacity(0.8),
                  borderRadius: BorderRadius.circular(borderRadius),
                  border: Border.all(color: AppColors.borderF1, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlphaOpacity(0.03),
                      blurRadius: 5,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Soft shadow
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(borderRadius),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlphaOpacity(0.01),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Items
                    Row(
                      children: List.generate(items.length, (i) {
                        final item = items[i];
                        final selected = i == currentIndex;

                        return Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => onTap(i),
                              borderRadius: BorderRadius.circular(borderRadius),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        if (item.customIconBuilder != null)
                                          item.customIconBuilder!(context, selected)
                                        else if (item.iconSvg.isNotEmpty)
                                          SvgPicture.asset(
                                            item.iconSvg,
                                            width: 24,
                                            height: 24,
                                            colorFilter: ColorFilter.mode(
                                              selected ? activeColor : inactiveColor,
                                              BlendMode.srcIn,
                                            ),
                                          )
                                        else
                                          Icon(
                                            selected
                                                ? (item.activeIcon ?? item.icon)
                                                : item.icon,
                                            size: 24,
                                            color: selected ? activeColor : inactiveColor,
                                          ),
                                        if ((item.badge ?? 0) > 0)
                                          Positioned(
                                            right: -8,
                                            top: -4,
                                            child: _Badge(count: item.badge!),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: selected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: selected ? activeColor : inactiveColor,
                                        height: 1.2,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final int count;
  const _Badge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.bottomBarDanger,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          height: 1,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
