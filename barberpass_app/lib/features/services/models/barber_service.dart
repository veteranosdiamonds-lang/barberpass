class BarberService {
  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final int durationMinutes;
  final String currency;
  final String barberId;
  final String barbershopId;
  final String imageUrl;
  final bool isActive;

  const BarberService({
    required this.id,
    required this.name,
    this.description = '',
    this.category = 'Corte',
    required this.price,
    this.durationMinutes = 30,
    this.currency = 'USD',
    this.barberId = '',
    this.barbershopId = '',
    this.imageUrl = '',
    this.isActive = true,
  });

  factory BarberService.fromJson(Map<String, dynamic> json) {
    return BarberService(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Corte',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      durationMinutes:
          (json['duration_minutes'] as num?)?.toInt() ?? 30,
      currency: json['currency']?.toString() ?? 'USD',
      barberId: json['barber_id']?.toString() ?? '',
      barbershopId: json['barbershop_id']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      isActive: json['is_active'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'duration_minutes': durationMinutes,
      'currency': currency,
      'barber_id': barberId,
      'barbershop_id': barbershopId,
      'image_url': imageUrl,
      'is_active': isActive,
    };
  }
}
