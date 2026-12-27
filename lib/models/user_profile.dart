class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.phone = '',
    this.address = '',
    this.loyaltyPoints = 0,
  });

  final String name;
  final String email;
  final String phone;
  final String address;
  final int loyaltyPoints;

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    int? loyaltyPoints,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'loyaltyPoints': loyaltyPoints,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: (json['name'] as String?) ?? 'Pelanggan Chilz',
      email: json['email'] as String,
      phone: (json['phone'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      loyaltyPoints: (json['loyaltyPoints'] as num?)?.toInt() ?? 0,
    );
  }
}
