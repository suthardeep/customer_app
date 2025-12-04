import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ValidatorUtils {
  ValidatorUtils._();

  static FormFieldValidator<String> get firstName => (String? value) {
        if (value!.isEmpty) {
          return null;
          // return "First name is required.";
        } else {
          return null;
        }
      };

  static FormFieldValidator<String> get lastName => (String? value) {
        if (value!.isEmpty) {
          return null;
          // return "Last name is required.";
        } else {
          return null;
        }
      };

  static FormFieldValidator<String> get username => (String? value) {
        if (value!.isEmpty) {
          return "User name is required.";
        } else {
          return null;
        }
      };

  static FormFieldValidator<String> get title => (String? value) {
        if (value!.isEmpty) {
          return "Title is required.";
        } else {
          return null;
        }
      };

  static FormFieldValidator<String> get description => (String? value) {
        if (value!.isEmpty) {
          return "Description is required.";
        } else {
          return null;
        }
      };

  static FormFieldValidator<String> get email => (String? value) {
        if (value!.isEmpty) {
          return null;
          // return "Email is required.";
        } else if (!GetUtils.isEmail(value)) {
          return "Email is not valid.";
        } else {
          return null;
        }
      };

  static FormFieldValidator<String> get password => (String? value) {
        if (value!.isEmpty) {
          return "Password is required.";
        } else if (value.length < 8) {
          return "Password should be atleast 8 character";
        } else {
          return null;
        }
      };

  static FormFieldValidator<String> get phone => (String? value) {
        if (value!.isEmpty) {
          return "Phone number is required.";
        } else if (!GetUtils.isPhoneNumber(value)) {
          return "Phone number is not valid.";
        } else {
          return null;
        }
      };

  static String? validateOTPLength(String value) {
    if (value.isEmpty) {
      return "Verification Code can't be empty";
    } else if (value.length < 6) {
      return "Verification Code must be 6 digit";
    }
    return null;
  }
}

