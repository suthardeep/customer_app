import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/example/example_controller.dart';

class ExampleScreen extends StatelessWidget {
  const ExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExampleController>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Example Screen'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(() => Text('Counter: ${controller.counter.value}')),
            ElevatedButton(
              onPressed: () => controller.increment(),
              child: const Text('Increment'),
            ),
          ],
        ),
      ),
    );
  }
}

