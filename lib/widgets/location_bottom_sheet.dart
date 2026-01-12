import 'package:aavak_egs/theme/app_colors.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/modules/address/add_edit_address_screen.dart';

class LocationBottomSheet extends StatelessWidget {
  const LocationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find<HomeController>();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (_, scrollController) {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Select Delivery Address',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Divider(color: AppColors.borderEE, thickness: 1),
              Expanded(
                child: Obx(() {
                  final isLoading = controller.isLoadingAddresses.value;
                  final addresses = controller.addresses;
                  final selected = controller.selectedAddressIndex.value;

                  if (isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (addresses.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_off, size: 48, color: AppColors.grey51),
                          const SizedBox(height: 16),
                          const Text(
                            'No addresses found',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.grey51,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Add an address to continue',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.grey51,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      final a = addresses[index];
                      final isSelected = selected == index;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Radio<int>(
                            value: index,
                            groupValue: selected,
                            onChanged: (v) => controller.selectAddress(v ?? 0),
                            visualDensity: VisualDensity.compact,
                            fillColor: WidgetStateColor.resolveWith(
                              (states) => AppColors.brandPrimary,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                5.g,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Text(
                                            a.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                          if (a.isDefault) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.brandPrimary.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'Default',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: AppColors.brandPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        if (!isSelected) {
                                          controller.selectAddress(index);
                                        } else {
                                          // Open edit screen when Edit tapped for selected
                                          Get.to(
                                            () => AddEditAddressScreen(
                                              address: a,
                                              index: index,
                                            ),
                                          );
                                        }
                                      },
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(50, 30),
                                        foregroundColor: AppColors.brandPrimary,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(isSelected ? 'Edit' : 'Select'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  a.displayLine,
                                  style: const TextStyle(
                                    color: AppColors.grey51,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'Mobile Number : ${a.phone}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.grey51,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                    separatorBuilder: (_, __) =>
                        const Divider(color: AppColors.borderEE, thickness: 1),
                    itemCount: addresses.length,
                  );
                }),
              ),
              10.g,
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: Colors.blue),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      Get.to(() => const AddEditAddressScreen());
                    },
                    child: const Text(
                      'Add new address',
                      style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              20.g,
            ],
          ),
        );
      },
    );
  }
}
