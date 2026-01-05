import 'dart:math';

import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/orders/return_order/return_order_controller.dart';

class ReturnOrderScreen extends GetView<ReturnOrderController> {
  const ReturnOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const SimpleAppBar(title: 'Return Order', showBack: true),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildReturnSection(),
            _buildProductSummary(),
            const Divider(height: 1, thickness: 1, color: AppColors.borderEE),
            _buildReasonSection(),
            const Divider(height: 1, thickness: 1, color: AppColors.borderEE),
            _buildPickupAddress(),
            SizedBox(height: 18),
            _buildTermsSection(),
            const SizedBox(height: 24),
            _buildConfirmButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildReturnSection() {
    return Container(
      color: AppColors.lightBackground,
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Return',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.grayAA,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Order ID: ${controller.order.id}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSummary() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderEE),
            ),
            clipBehavior: Clip.hardEdge,
            child: CachedNetworkImage(
              imageUrl: controller.order.image,
              fit: BoxFit.cover,
              placeholder: (c, u) => Container(color: AppColors.lightBackground),
              errorWidget: (c, u, e) => Container(color: AppColors.lightBackground),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        controller.order.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                    Text(
                      '₹${controller.order.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Quantity: ${controller.order.quantity}',
                  style: const TextStyle(fontSize: 12, color: AppColors.grayAA),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reason for return',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.borderEE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.selectedReason.value,
                  hint: const Text(
                    'Select a reason',
                    style: TextStyle(color: AppColors.grayAA, fontSize: 14),
                  ),
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.grayAA),
                  items: controller.returnReasons
                      .map(
                        (reason) => DropdownMenuItem(
                          value: reason,
                          child: Text(reason, style: const TextStyle(fontSize: 14)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => controller.selectReason(value),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller.descriptionController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Write something about it',
              filled: true,
              fillColor: AppColors.white,
              hintStyle: const TextStyle(color: AppColors.grayAA, fontSize: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.borderEE),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.borderEE),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.brandPrimary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 8),
          _buildImageUpload(),
        ],
      ),
    );
  }

  Widget _buildImageUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            // TODO: Implement image picker
          },
          child: CustomPaint(
            painter: DottedBorderPainter(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  Icon(Icons.cloud_upload_outlined, size: 48, color: AppColors.grayAA),
                  const SizedBox(height: 12),
                  const Text(
                    'Click here to upload images',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.grayAA,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Obx(
          () => controller.uploadedImages.isNotEmpty
              ? Column(
                  children: [
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.uploadedImages.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.borderEE),
                                  ),
                                  child: Image.network(
                                    controller.uploadedImages[index],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: -8,
                                  right: -8,
                                  child: GestureDetector(
                                    onTap: () => controller.removeImage(index),
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 12,
                                      ),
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
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildPickupAddress() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pickup Address',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            controller.order.shippingName,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            controller.order.shippingAddress,
            style: const TextStyle(fontSize: 12, color: AppColors.grey51, height: 1.4),
          ),
          const SizedBox(height: 4),
          Text(
            'Contact Number: ${controller.order.shippingPhone}',
            style: const TextStyle(fontSize: 12, color: AppColors.grey51),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsSection() {
    return Container(
      color: AppColors.tACLightColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Term & Conditions',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '• All returned items must be unused and include their original tags and packaging.\n\n'
              '• Returns are accepted within 15 days of the delivery date.\n\n'
              '• Once your order is picked up, the refund will be processed to your selected payment method within 12-15 working days, provided the returned items pass the quality check.',
              style: TextStyle(fontSize: 13, color: AppColors.grey51, height: 1.6),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                // TODO: Open full terms & conditions
              },
              child: const Text(
                'Read More',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.brandPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.brandPrimary, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () => controller.submitReturn(),
          child: const Text(
            'Confirm',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.brandPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class DottedBorderPainter extends CustomPainter {
  final double borderRadius = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.borderEE
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final double dashWidth = 4;
    final double dashSpace = 3;
    final double radius = borderRadius;

    // Draw top-left corner arc
    _drawDashedCornerArc(
      canvas,
      paint,
      Offset(radius, radius),
      radius,
      180,
      270,
      dashWidth,
      dashSpace,
    );

    // Draw top border
    double startX = radius;
    while (startX < size.width - radius) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }

    // Draw top-right corner arc
    _drawDashedCornerArc(
      canvas,
      paint,
      Offset(size.width - radius, radius),
      radius,
      270,
      360,
      dashWidth,
      dashSpace,
    );

    // Draw right border
    double startY = radius;
    while (startY < size.height - radius) {
      canvas.drawLine(
        Offset(size.width, startY),
        Offset(size.width, startY + dashWidth),
        paint,
      );
      startY += dashWidth + dashSpace;
    }

    // Draw bottom-right corner arc
    _drawDashedCornerArc(
      canvas,
      paint,
      Offset(size.width - radius, size.height - radius),
      radius,
      0,
      90,
      dashWidth,
      dashSpace,
    );

    // Draw bottom border
    double startX2 = size.width - radius;
    while (startX2 > radius) {
      canvas.drawLine(
        Offset(startX2, size.height),
        Offset(startX2 - dashWidth, size.height),
        paint,
      );
      startX2 -= dashWidth + dashSpace;
    }

    // Draw bottom-left corner arc
    _drawDashedCornerArc(
      canvas,
      paint,
      Offset(radius, size.height - radius),
      radius,
      90,
      180,
      dashWidth,
      dashSpace,
    );

    // Draw left border
    double startY2 = size.height - radius;
    while (startY2 > radius) {
      canvas.drawLine(Offset(0, startY2), Offset(0, startY2 - dashWidth), paint);
      startY2 -= dashWidth + dashSpace;
    }
  }

  void _drawDashedCornerArc(
    Canvas canvas,
    Paint paint,
    Offset center,
    double radius,
    double startAngle,
    double endAngle,
    double dashWidth,
    double dashSpace,
  ) {
    const pi = 3.14159265359;
    final angleDiff = (endAngle - startAngle) * (pi / 180);
    final arcLength = radius * angleDiff;

    double currentLength = 0;
    bool isDash = true;

    while (currentLength < arcLength) {
      final segmentLength = isDash ? dashWidth : dashSpace;
      final nextLength = (currentLength + segmentLength).clamp(0.0, arcLength);

      if (isDash) {
        final startAngleRad = startAngle * (pi / 180) + (currentLength / radius);
        final endAngleRad = startAngle * (pi / 180) + (nextLength / radius);

        final startPoint = Offset(
          center.dx + radius * cos(startAngleRad),
          center.dy + radius * sin(startAngleRad),
        );
        final endPoint = Offset(
          center.dx + radius * cos(endAngleRad),
          center.dy + radius * sin(endAngleRad),
        );

        canvas.drawLine(startPoint, endPoint, paint);
      }

      currentLength = nextLength;
      isDash = !isDash;
    }
  }

  @override
  bool shouldRepaint(DottedBorderPainter oldDelegate) => false;
}
