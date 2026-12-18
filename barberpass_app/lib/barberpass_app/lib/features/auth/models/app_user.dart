class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String avatarUrl;
  final String city;
  final bool isVerified;
  final bool isActive;
  final DateTime? createdAt;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.role = 'client',
    this.avatarUrl = '',
    this.city = '',
    this.isVerified = false,
    this.isActive = true,
    this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? 'client',
      avatarUrl: json['avatar_url']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      isVerified: json['is_verified'] == true,
      isActive: json['is_active'] != false,
      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'avatar_url': avatarUrl,
      'city': city,
      'is_verified': isVerified,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
