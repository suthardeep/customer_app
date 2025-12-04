import 'package:get/get.dart';

class ExampleController extends GetxController {
  var counter = 0.obs;

  void increment() {
    counter.value++;
  }

  @override
  void onInit() {
    super.onInit();
    // Initialize controller
  }

  @override
  void onReady() {
    super.onReady();
    // Called after the widget is rendered
  }

  @override
  void onClose() {
    // Clean up resources
    super.onClose();
  }
}

