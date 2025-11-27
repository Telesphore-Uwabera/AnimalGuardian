import 'dart:convert';

enum UserRole {
  farmer,
  sectorVet,
  localVet,
}

extension UserRoleExtension on UserRole {
  String get name {
    switch (this) {
      case UserRole.farmer:
        return 'Farmer';
      case UserRole.sectorVet:
        return 'Sector Veterinarian';
      case UserRole.localVet:
        return 'Local Veterinarian';
    }
  }
  
  String get apiValue {
    switch (this) {
      case UserRole.farmer:
        return 'farmer';
      case UserRole.sectorVet:
        return 'sector_vet';
      case UserRole.localVet:
        return 'local_vet';
    }
  }
}

class User {
  final String id;
  final String phoneNumber;
  final String firstName;
  final String lastName;
  final String? email;
  final UserRole role;
  final String? location;
  final String? district;
  final bool isVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.phoneNumber,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.email,
    this.location,
    this.district,
    this.isVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
  
  String get roleDisplayName => role.name;
  
  bool get isFarmer => role == UserRole.farmer;
  bool get isSectorVet => role == UserRole.sectorVet;
  bool get isLocalVet => role == UserRole.localVet;
  bool get isVeterinarian => isSectorVet || isLocalVet;

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id']?.toString() ?? '',
      phoneNumber: map['phone_number'] ?? map['phoneNumber'] ?? '',
      firstName: map['first_name'] ?? map['firstName'] ?? '',
      lastName: map['last_name'] ?? map['lastName'] ?? '',
      email: map['email'],
      role: _parseUserRole(map['role'] ?? map['user_type'] ?? 'farmer'),
      location: map['location'],
      district: map['district'],
      isVerified: map['is_verified'] ?? map['isVerified'] ?? false,
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : map['createdAt'] != null 
              ? DateTime.parse(map['createdAt'])
              : null,
      updatedAt: map['updated_at'] != null 
          ? DateTime.parse(map['updated_at']) 
          : map['updatedAt'] != null 
              ? DateTime.parse(map['updatedAt'])
              : null,
    );
  }

  static UserRole _parseUserRole(String roleString) {
    switch (roleString.toLowerCase()) {
      case 'farmer':
        return UserRole.farmer;
      case 'sector_vet':
      case 'sector_veterinarian':
        return UserRole.sectorVet;
      case 'local_vet':
      case 'local_veterinarian':
        return UserRole.localVet;
      default:
        return UserRole.farmer;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'role': role.apiValue,
      'location': location,
      'district': district,
      'is_verified': isVerified,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));

  User copyWith({
    String? id,
    String? phoneNumber,
    String? firstName,
    String? lastName,
    String? email,
    UserRole? role,
    String? location,
    String? district,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      role: role ?? this.role,
      location: location ?? this.location,
      district: district ?? this.district,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: $fullName, role: ${role.name}, phone: $phoneNumber)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is User &&
      other.id == id &&
      other.phoneNumber == phoneNumber &&
      other.role == role;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      phoneNumber.hashCode ^
      role.hashCode;
  }
}