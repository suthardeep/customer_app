import 'package:get/get.dart';

class SubCategory {
  final String id;
  final String name;
  final String? imageUrl;
  final RxBool isSelected = false.obs;

  SubCategory({required this.id, required this.name, this.imageUrl});
}
