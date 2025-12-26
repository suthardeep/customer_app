import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aavak_egs/models/address_model.dart';
import 'package:aavak_egs/modules/home/home_controller.dart';
import 'package:aavak_egs/custom/custom_text_field.dart';
import 'package:aavak_egs/custom/custom_appbar.dart';
import 'package:aavak_egs/custom/custom_button.dart';
import 'package:aavak_egs/utils/snackbar_utils.dart';

class AddEditAddressScreen extends StatefulWidget {
  final AddressModel? address;
  final int? index;

  const AddEditAddressScreen({super.key, this.address, this.index});

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _houseController;
  late final TextEditingController _streetController;
  late final TextEditingController _zipController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  bool _isDefault = false;

  HomeController get _controller => Get.find<HomeController>();

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _nameController = TextEditingController(text: a?.name ?? '');
    _mobileController = TextEditingController(text: a?.mobileNumber ?? '');
    _houseController = TextEditingController(text: a?.house ?? '');
    _streetController = TextEditingController(text: a?.street ?? '');
    _zipController = TextEditingController(text: a?.pincode ?? '');
    _cityController = TextEditingController(text: a?.city ?? '');
    _stateController = TextEditingController(text: a?.state ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _houseController.dispose();
    _streetController.dispose();
    _zipController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  void _save() {
    // Manual validation because CustomTextField is not a FormField
    if (_nameController.text.trim().isEmpty) {
      SnackBarUtils.showSimple(title: 'Please enter full name');
      return;
    }
    if (_mobileController.text.trim().isEmpty) {
      SnackBarUtils.showSimple(title: 'Please enter mobile number');
      return;
    }

    final model = AddressModel(
      id: widget.address?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      house: _houseController.text.trim(),
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pincode: _zipController.text.trim(),
      mobileNumber: _mobileController.text.trim(),
      contactNumber: _mobileController.text.trim(),
    );

    if (widget.index != null) {
      _controller.updateAddress(widget.index!, model);
    } else {
      _controller.addAddress(model);
    }

    Get.back();
  }

  Widget textField(
    TextEditingController controller,
    String hint, [
    bool isNumber = false,
  ]) {
    return CustomTextField(
      textEditingController: controller,
      label: hint,
      isFilled: false,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      borderRadius: 8,
      textColor: Color(0xff6D6D6D),
      borderColor: AppColors.borderEE,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.address != null;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(
        title: isEdit ? 'Edit Address' : 'Add Address',
        showBack: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                textField(_nameController, 'Full Name'),
                const SizedBox(height: 12),
                textField(_mobileController, 'Mobile Number', true),
                const SizedBox(height: 12),
                textField(_houseController, 'House No, Apartment, Lane number'),
                const SizedBox(height: 12),
                textField(_streetController, 'Street Name, Area name'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: textField(_zipController, 'Zip Code', true)),
                    const SizedBox(width: 12),
                    Expanded(child: textField(_cityController, 'City')),
                  ],
                ),
                const SizedBox(height: 12),
                textField(_stateController, 'State'),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isDefault = !_isDefault;
                    });
                  },
                  child: Row(
                    children: [
                      Checkbox(
                        value: _isDefault,
                        visualDensity: VisualDensity.compact,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                          side: BorderSide(color: Color(0xffCBCBCB), width: 0.5),
                        ),

                        activeColor: AppColors.brandPrimary,
                        onChanged: (v) => setState(() => _isDefault = v ?? false),
                      ),
                      const Text('Set as Default Address'),
                    ],
                  ),
                ),
                const Spacer(),
                CustomRaisedButton(
                  onTap: _save,
                  bgColor: AppColors.brandPrimary,
                  width: double.infinity,
                  text: isEdit ? 'Save Changes' : 'Save Address',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
