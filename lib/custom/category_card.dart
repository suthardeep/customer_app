import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final String? imageUrl;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback? onTap;
  final double size;
  final double borderRadius;

  const CategoryCard({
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
            placeholder: (context, url) => Container(color: Colors.grey.shade100),
            errorWidget: (context, url, error) =>
                Icon(icon ?? Icons.image, color: Colors.grey.shade400),
          )
        : Icon(icon ?? Icons.image, color: Colors.grey.shade600, size: size / 2);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          splashColor: Color(0xffB0E6FA),
          highlightColor: Color(0xffB0E6FA),
          focusColor: Color(0xffB0E6FA),
          hoverColor: Color(0xffB0E6FA),
          overlayColor: WidgetStateProperty.resolveWith((states) => Color(0xffB0E6FA)),
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Container(
            height: size + 10,
            width: size,
            decoration: BoxDecoration(
              // gradient: LinearGradient(
              //   colors: isSelected
              //       ? [Color(0xffB0E6FA), Colors.white]
              //       : [Colors.white, Colors.white],
              //   begin: Alignment.topCenter,
              //   end: Alignment.bottomCenter,
              // ),
              borderRadius: BorderRadius.circular(borderRadius),
              border: isSelected
                  ? Border.all(color: const Color(0xFF00AFEF), width: 1.0)
                  : null,
            ),
            padding: const EdgeInsets.all(15),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius - 6),
              child: visual,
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
