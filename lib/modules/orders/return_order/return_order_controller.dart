import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/orders/orders_controller.dart';

class ReturnOrderController extends GetxController {
  final OrderItem order = Get.arguments as OrderItem;

  final Rx<String?> selectedReason = Rx<String?>(null);
  final TextEditingController descriptionController = TextEditingController();
  final RxList<String> uploadedImages = <String>[].obs;
  final RxBool expandTerms = false.obs;

  final List<String> returnReasons = [
    'Damaged Product',
    'Wrong Item',
    'Not as Described',
    'Poor Quality',
    'Changed Mind',
    'Other',
  ];

  bool get isFormValid =>
      selectedReason.value != null && descriptionController.text.isNotEmpty;

  void selectReason(String? reason) {
    selectedReason.value = reason;
  }

  void toggleTerms() {
    expandTerms.value = !expandTerms.value;
  }

  void removeImage(int index) {
    uploadedImages.removeAt(index);
  }

  void addImage(String imagePath) {
    uploadedImages.add(imagePath);
  }

  void submitReturn() {
    if (!isFormValid) {
      Get.snackbar(
        'Error',
        'Please fill all required fields',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // TODO: Process return order API call
    Get.snackbar(
      'Success',
      'Return request submitted successfully',
      snackPosition: SnackPosition.BOTTOM,
    );
    Get.back();
  }

  @override
  void onClose() {
    descriptionController.dispose();
    super.onClose();
  }
}
