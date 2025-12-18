import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:get/get_utils/get_utils.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final String? imageUrl;
  final IconData? icon;
  final bool isSelected;
  final bool onlyShowTopBorder;
  final VoidCallback? onTap;
  final double size;
  final double borderRadius;

  const CategoryCard({
    super.key,
    required this.title,
    this.imageUrl,
    this.icon,
    this.isSelected = false,
    this.onlyShowTopBorder = false,
    this.onTap,
    this.size = 100,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final Widget visual = imageUrl != null
        ? CachedNetworkImage(
            imageUrl: imageUrl!,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(color: AppColors.lightDivider),
            errorWidget: (context, url, error) =>
                Icon(icon ?? Icons.image, color: AppColors.lightTextSecondary),
          )
        : Icon(icon ?? Icons.image, color: Colors.grey.shade600, size: size / 2);

    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: Ink(
            height: size + 10,
            width: size,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isSelected
                    ? [Color(0xffB0E6FA), Colors.white]
                    : [Colors.white, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(borderRadius),
              border: isSelected
                  ? onlyShowTopBorder
                        ? Border(
                            top: BorderSide(color: AppColors.accentBorder, width: 1.0),
                          )
                        : Border.all(color: AppColors.accentBorder, width: 1.0)
                  : null,
            ),
            child: InkWell(
              splashColor: AppColors.cyanLight,
              highlightColor: AppColors.cyanLight,
              focusColor: AppColors.cyanLight,
              hoverColor: AppColors.cyanLight,
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => AppColors.cyanLight,
              ),
              onTap: onTap,
              borderRadius: BorderRadius.circular(borderRadius),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(borderRadius - 6),
                child: visual,
              ).paddingAll(15),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          maxLines: 2,
        ),
      ],
    );
  }
}

class SubCategoryCard extends StatelessWidget {
  final String title;
  final String? imageUrl;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback? onTap;
  final double size;
  final double borderRadius;

  const SubCategoryCard({
    super.key,
    required this.title,
    this.imageUrl,
    this.icon,
    this.isSelected = false,
    this.onTap,
    this.size = 100,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final Widget visual = imageUrl != null
        ? CachedNetworkImage(
            imageUrl: imageUrl!,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(color: AppColors.lightDivider),
            errorWidget: (context, url, error) =>
                Icon(icon ?? Icons.image, color: AppColors.lightTextSecondary),
          )
        : Icon(icon ?? Icons.image, color: Colors.grey.shade600, size: size / 2);

    return Material(
      key: key,
      color: Colors.transparent,
      child: Ink(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cyanLighter : Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          border: isSelected
              ? Border.all(color: AppColors.accentBorder1, width: 1.0)
              : Border.all(color: AppColors.borderEE, width: 1.0),
        ),
        child: InkWell(
          splashColor: AppColors.cyanLight,
          highlightColor: AppColors.cyanLight,
          focusColor: AppColors.cyanLight,
          hoverColor: AppColors.cyanLight,
          overlayColor: WidgetStateProperty.resolveWith((states) => AppColors.cyanLight),
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(borderRadius - 6),
                child: visual,
              ).paddingAll(15),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? AppColors.deepTeal : AppColors.darkerGreyText,
                ),
                maxLines: 2,
              ).paddingSymmetric(horizontal: 4),
            ],
          ),
        ),
      ),
    );
  }
}
