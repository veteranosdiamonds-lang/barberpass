class Booking {
  final String id;
  final String clientId;
  final String barberId;
  final String barbershopId;
  final String serviceId;
  final DateTime dateTime;
  final int durationMinutes;
  final double price;
  final String currency;
  final String status;
  final String notes;
  final DateTime? createdAt;

  const Booking({
    required this.id,
    required this.clientId,
    required this.barberId,
    required this.barbershopId,
    required this.serviceId,
    required this.dateTime,
    this.durationMinutes = 30,
    required this.price,
    this.currency = 'USD',
    this.status = 'pending',
    this.notes = '',
    this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id']?.toString() ?? '',
      clientId: json['client_id']?.toString() ?? '',
      barberId: json['barber_id']?.toString() ?? '',
      barbershopId: json['barbershop_id']?.toString() ?? '',
      serviceId: json['service_id']?.toString() ?? '',
      dateTime: DateTime.tryParse(
            json['date_time']?.toString() ?? '',
          ) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      durationMinutes:
          (json['duration_minutes'] as num?)?.toInt() ?? 30,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      currency: json['currency']?.toString() ?? 'USD',
      status: json['status']?.toString() ?? 'pending',
      notes: json['notes']?.toString() ?? '',
      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'barber_id': barberId,
      'barbershop_id': barbershopId,
      'service_id': serviceId,
      'date_time': dateTime.toIso8601String(),
      'duration_minutes': durationMinutes,
      'price': price,
      'currency': currency,
      'status': status,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
