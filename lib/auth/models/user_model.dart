// lib/models/user_model.dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String countryCode;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.countryCode,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      countryCode: json['country_code'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "name": name,
      "email": email,
      "mobile": mobile,
      "country_code": countryCode,
    };
  }
}
