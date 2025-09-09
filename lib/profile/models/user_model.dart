import 'package:aartisau/profile/models/address_model.dart';

class UserModel {
  String? id;
  final String? name;
  final String? email;
  final String? phone;
  final List<AddressModel>? addresses;
  final AddressModel? defaultAddress;
  final String? fullDefaultAddress;
  final bool? isProfileComplete;

  UserModel({
    this.id,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.addresses = const [],
    this.defaultAddress,
    this.fullDefaultAddress = '',
    this.isProfileComplete = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? json['mobile'] ?? '',
      addresses: (json['addresses'] as List<dynamic>?)
          ?.map((e) => AddressModel.fromJson(e))
          .toList(),
      defaultAddress: json['defaultAddress'] != null
          ? AddressModel.fromJson(json['defaultAddress'])
          : null,
      fullDefaultAddress: json['fullDefaultAddress'] ?? '',
      isProfileComplete: json['isProfileComplete'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "phone": phone,
      "addresses": addresses?.map((addr) => addr.toJson()).toList(),
      "defaultAddress": defaultAddress?.toJson(),
      "fullDefaultAddress": fullDefaultAddress,
      "isProfileComplete": isProfileComplete,
    };
  }
}
