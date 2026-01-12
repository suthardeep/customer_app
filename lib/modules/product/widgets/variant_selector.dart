import 'package:aavak_egs/modules/product/product_detail_controller.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Widget to select size variant
class SizeVariantSelector extends StatelessWidget {
  const SizeVariantSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();
    final sizes = controller.availableSizes;

    if (sizes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Size',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.lightText,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(sizes.length, (index) {
              final isSelected = controller.selectedSizeIndex.value == index;
              return GestureDetector(
                onTap: () => controller.selectSize(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? AppColors.favoriteBlue : AppColors.lightBorder,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: isSelected
                        ? AppColors.favoriteBlue.withOpacity(0.1)
                        : Colors.white,
                  ),
                  child: Text(
                    sizes[index],
                    style: TextStyle(
                      color: isSelected ? AppColors.favoriteBlue : AppColors.lightText,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ],
    );
  }
}

/// Widget to select color variant
class ColorVariantSelector extends StatelessWidget {
  const ColorVariantSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();
    final colors = controller.availableColors;

    if (colors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Color',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.lightText,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(colors.length, (index) {
              final isSelected = controller.selectedColorIndex.value == index;
              final colorValue = colors[index];

              return GestureDetector(
                onTap: () => controller.selectColor(index),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? AppColors.favoriteBlue : AppColors.lightBorder,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.lightBackground,
                  ),
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _parseColor(colorValue),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ],
    );
  }

  /// Parse color from hex string or color name
  Color _parseColor(String colorValue) {
    // If it's a hex color
    if (colorValue.startsWith('#')) {
      try {
        final hexColor = colorValue.replaceAll('#', '');
        return Color(int.parse('FF$hexColor', radix: 16));
      } catch (e) {
        return Colors.grey;
      }
    }

    // Named colors
    switch (colorValue.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      case 'pink':
        return Colors.pink;
      case 'brown':
        return Colors.brown;
      case 'grey':
      case 'gray':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}

/// Widget to display selected variant info
class SelectedVariantInfo extends StatelessWidget {
  const SelectedVariantInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductDetailController>();

    return Obx(() {
      final variant = controller.selectedVariant.value;

      if (variant == null) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.lightBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.lightBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Selected: ${variant.displayName}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'SKU: ${variant.aavakSku}',
                    style: const TextStyle(color: AppColors.grayAA, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '₹${variant.sellingPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.favoriteBlue,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '₹${variant.mrp.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grayAA,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const Spacer(),
                if (variant.quantity > 0)
                  Text(
                    '${variant.quantity} in stock',
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  const Text(
                    'Out of stock',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
