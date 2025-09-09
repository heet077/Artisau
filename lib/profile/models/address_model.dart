class AddressModel {
  final String label;
  final String street;
  final String city;
  final String state;
  final String pincode;
  final String country;
  final double latitude;
  final double longitude;
  final bool isDefault;
  final String? id;

  AddressModel({
    required this.label,
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    this.id,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    final coordinates = json['coordinates'] ?? {};
    return AddressModel(
      label: json['label'],
      street: json['street'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      country: json['country'],
      latitude: (coordinates['latitude'] ?? 0).toDouble(),
      longitude: (coordinates['longitude'] ?? 0).toDouble(),
      isDefault: json['isDefault'] ?? false,
      id: json['_id'] ?? json['id'], // Handle both _id and id
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'street': street,
      'city': city,
      'state': state,
      'pincode': pincode,
      'country': country,
      'coordinates': {
        'latitude': latitude,
        'longitude': longitude,
      },
      'isDefault': isDefault,
      'id': id, // Use _id for consistency with backend
    };
  }
}
