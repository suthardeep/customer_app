import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/orders/orders_controller.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';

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
      SnackBarUtils.showSimple(
        title: 'Error',
        message: 'Please fill all required fields',
        color: Colors.red,
      );
      return;
    }

    // TODO: Process return order API call
    SnackBarUtils.showSimple(
      title: 'Success',
      message: 'Return request submitted successfully',
      color: Colors.green,
    );
    Get.back();
  }

  @override
  void onClose() {
    descriptionController.dispose();
    super.onClose();
  }
}
