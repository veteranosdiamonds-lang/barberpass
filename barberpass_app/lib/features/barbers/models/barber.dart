class Barber {
  final String id;
  final String name;
  final String barbershopId;
  final String specialty;
  final String bio;
  final String phone;
  final String imageUrl;
  final double rating;
  final int totalReviews;
  final bool isVerified;
  final bool isAvailable;

  const Barber({
    required this.id,
    required this.name,
    this.barbershopId = '',
    this.specialty = '',
    this.bio = '',
    this.phone = '',
    this.imageUrl = '',
    this.rating = 0,
    this.totalReviews = 0,
    this.isVerified = false,
    this.isAvailable = true,
  });

  factory Barber.fromJson(Map<String, dynamic> json) {
    return Barber(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      barbershopId: json['barbershop_id']?.toString() ?? '',
      specialty: json['specialty']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
      isVerified: json['is_verified'] == true,
      isAvailable: json['is_available'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'barbershop_id': barbershopId,
      'specialty': specialty,
      'bio': bio,
      'phone': phone,
      'image_url': imageUrl,
      'rating': rating,
      'total_reviews': totalReviews,
      'is_verified': isVerified,
      'is_available': isAvailable,
    };
  }
}
