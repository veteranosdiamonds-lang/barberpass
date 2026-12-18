class Barbershop {
  final String id;
  final String name;
  final String description;
  final String address;
  final String city;
  final String country;
  final String phone;
  final String imageUrl;
  final double? latitude;
  final double? longitude;
  final double rating;
  final bool isVerified;
  final bool isActive;

  const Barbershop({
    required this.id,
    required this.name,
    this.description = '',
    this.address = '',
    this.city = '',
    this.country = 'Venezuela',
    this.phone = '',
    this.imageUrl = '',
    this.latitude,
    this.longitude,
    this.rating = 0,
    this.isVerified = false,
    this.isActive = true,
  });

  factory Barbershop.fromJson(Map<String, dynamic> json) {
    return Barbershop(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      country: json['country']?.toString() ?? 'Venezuela',
      phone: json['phone']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      isVerified: json['is_verified'] == true,
      isActive: json['is_active'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'city': city,
      'country': country,
      'phone': phone,
      'image_url': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'is_verified': isVerified,
      'is_active': isActive,
    };
  }
}

