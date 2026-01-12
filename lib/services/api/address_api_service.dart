import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/api_const.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/models/address_model.dart';

/// Service for address-related API calls
class AddressApiService {
  AddressApiService._();
  static final AddressApiService instance = AddressApiService._();

  /// Get all addresses for the logged-in customer
  ///
  /// Example:
  /// ```dart
  /// final response = await AddressApiService.instance.getAddresses();
  /// if (response.status == ApiStatus.success) {
  ///   final addresses = response.data;
  ///   print('Total addresses: ${addresses.length}');
  /// }
  /// ```
  Future<ApiRes<List<AddressModel>>> getAddresses() async {
    try {
      final response = await Api.client.get<List<AddressModel>>(
        endPoint: ApiConst.addresses,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Get a specific address by ID
  ///
  /// Parameters:
  /// - [addressId]: The address ID to fetch
  ///
  /// Example:
  /// ```dart
  /// final response = await AddressApiService.instance.getAddressById(
  ///   addressId: 'd32d351d-58dd-4068-ac8b-d0f58ab5d6bb',
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   final address = response.data;
  ///   print('Address: ${address.displayLine}');
  /// }
  /// ```
  Future<ApiRes<AddressModel>> getAddressById({
    required String addressId,
  }) async {
    try {
      final response = await Api.client.get<AddressModel>(
        endPoint: '${ApiConst.addresses}/$addressId',
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Create a new address
  ///
  /// Parameters:
  /// - [name]: Full name
  /// - [phone]: Phone number
  /// - [addressLine1]: Primary address line
  /// - [addressLine2]: Secondary address line (optional)
  /// - [city]: City name
  /// - [state]: State name
  /// - [pincode]: Pincode/ZIP code
  /// - [landmark]: Landmark (optional)
  /// - [addressType]: Address type - HOME, WORK, or OTHER (default: HOME)
  /// - [isDefault]: Whether this should be the default address (default: false)
  ///
  /// Example:
  /// ```dart
  /// final response = await AddressApiService.instance.createAddress(
  ///   name: 'John Doe',
  ///   phone: '9876543210',
  ///   addressLine1: '104, Ashirwad Paras',
  ///   addressLine2: 'Corporate Road, Opp Prahalad Nagar Garden',
  ///   city: 'Ahmedabad',
  ///   state: 'Gujarat',
  ///   pincode: '380015',
  ///   landmark: 'Near Prahlad Nagar Garden',
  ///   addressType: 'HOME',
  ///   isDefault: true,
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   // Address created successfully
  ///   final address = response.data;
  /// }
  /// ```
  Future<ApiRes<AddressModel>> createAddress({
    required String name,
    required String phone,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String pincode,
    String? landmark,
    String addressType = 'HOME',
    bool isDefault = false,
  }) async {
    try {
      final requestBody = {
        'fullName': name, // API expects fullName, not name
        'phone': phone,
        'addressLine1': addressLine1,
        if (addressLine2 != null && addressLine2.isNotEmpty)
          'addressLine2': addressLine2,
        'city': city,
        'state': state,
        'pincode': pincode,
        if (landmark != null && landmark.isNotEmpty) 'landmark': landmark,
        'addressType': addressType
            .toLowerCase(), // API expects lowercase: home, work, other
        'isDefault': isDefault,
      };

      final response = await Api.client.post<AddressModel>(
        endPoint: ApiConst.addresses,
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Update an existing address
  ///
  /// Parameters:
  /// - [addressId]: The address ID to update
  /// - [name]: Full name
  /// - [phone]: Phone number
  /// - [addressLine1]: Primary address line
  /// - [addressLine2]: Secondary address line (optional)
  /// - [city]: City name
  /// - [state]: State name
  /// - [pincode]: Pincode/ZIP code
  /// - [landmark]: Landmark (optional)
  /// - [addressType]: Address type - HOME, WORK, or OTHER (default: HOME)
  /// - [isDefault]: Whether this should be the default address (default: false)
  ///
  /// Example:
  /// ```dart
  /// final response = await AddressApiService.instance.updateAddress(
  ///   addressId: 'd32d351d-58dd-4068-ac8b-d0f58ab5d6bb',
  ///   name: 'John Doe',
  ///   phone: '9876543210',
  ///   addressLine1: '104, Ashirwad Paras',
  ///   city: 'Ahmedabad',
  ///   state: 'Gujarat',
  ///   pincode: '380015',
  ///   isDefault: true,
  /// );
  /// ```
  Future<ApiRes<AddressModel>> updateAddress({
    required String addressId,
    required String name,
    required String phone,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String pincode,
    String? landmark,
    String addressType = 'HOME',
    bool isDefault = false,
  }) async {
    try {
      final requestBody = {
        'fullName': name, // API expects fullName, not name
        'phone': phone,
        'addressLine1': addressLine1,
        if (addressLine2 != null && addressLine2.isNotEmpty)
          'addressLine2': addressLine2,
        'city': city,
        'state': state,
        'pincode': pincode,
        if (landmark != null && landmark.isNotEmpty) 'landmark': landmark,
        'addressType': addressType
            .toLowerCase(), // API expects lowercase: home, work, other
        'isDefault': isDefault,
      };

      final response = await Api.client.put<AddressModel>(
        endPoint: '${ApiConst.addresses}/$addressId',
        requestBody: requestBody,
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete an address
  ///
  /// Parameters:
  /// - [addressId]: The address ID to delete
  ///
  /// Example:
  /// ```dart
  /// final response = await AddressApiService.instance.deleteAddress(
  ///   addressId: 'd32d351d-58dd-4068-ac8b-d0f58ab5d6bb',
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   // Address deleted successfully
  /// }
  /// ```
  Future<ApiRes<dynamic>> deleteAddress({required String addressId}) async {
    try {
      final response = await Api.client.delete<dynamic>(
        endPoint: '${ApiConst.addresses}/$addressId',
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Set an address as default
  ///
  /// This will automatically unset any previously default address
  ///
  /// Parameters:
  /// - [addressId]: The address ID to set as default
  ///
  /// Example:
  /// ```dart
  /// final response = await AddressApiService.instance.setDefaultAddress(
  ///   addressId: 'd32d351d-58dd-4068-ac8b-d0f58ab5d6bb',
  /// );
  /// if (response.status == ApiStatus.success) {
  ///   // Address set as default successfully
  /// }
  /// ```
  Future<ApiRes<AddressModel>> setDefaultAddress({
    required String addressId,
  }) async {
    try {
      final response = await Api.client.patch<AddressModel>(
        endPoint: '${ApiConst.addresses}/$addressId/default',
        cacheRes: false,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}
