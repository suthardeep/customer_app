class AddressModel {
  final String id;
  final String name;
  final String house; // house no / apartment
  final String street; // street / area
  final String city;
  final String state;
  final String pincode;
  final String mobileNumber;
  final String contactNumber;

  AddressModel({
    required this.id,
    required this.name,
    this.house = '',
    this.street = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    required this.mobileNumber,
    required this.contactNumber,
  });

  String get fullAddress {
    final parts = <String>[];
    if (house.isNotEmpty) parts.add(house);
    if (street.isNotEmpty) parts.add(street);
    return parts.join(', ');
  }

  String get displayLine {
    final parts = <String>[];
    if (fullAddress.isNotEmpty) parts.add(fullAddress);
    if (city.isNotEmpty) parts.add(city);
    if (pincode.isNotEmpty) parts.add(pincode);
    return parts.join(', ');
  }
}
