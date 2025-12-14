import 'package:equatable/equatable.dart';

/// Represents a user in the application.
class UserModel extends Equatable {
  final String id; // Firebase UID
  final String phone; // Unique phone number
  final String? name; // User display name (optional)
  final String? email; // User email address (optional)
  final String role; // 'admin' or 'user'
  final String language; // 'ar' or 'en'
  final DateTime? prayerStartDate; // Start date for prayer tracking
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.phone,
    this.name,
    this.email,
    required this.role,
    required this.language,
    this.prayerStartDate,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone': phone,
      'name': name,
      'email': email,
      'role': role,
      'language': language,
      'prayerStartDate': prayerStartDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      name: map['name'] as String?,
      email: map['email'] as String?,
      role: map['role'] as String? ?? 'user',
      language: map['language'] as String? ?? 'ar',
      prayerStartDate: map['prayerStartDate'] != null
          ? DateTime.parse(map['prayerStartDate'] as String)
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  UserModel copyWith({
    String? id,
    String? phone,
    String? name,
    String? email,
    String? role,
    String? language,
    DateTime? prayerStartDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      language: language ?? this.language,
      prayerStartDate: prayerStartDate ?? this.prayerStartDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        phone,
        name,
        email,
        role,
        language,
        prayerStartDate,
        createdAt,
        updatedAt,
      ];
}

/// Represents an authentication result.
class AuthResult extends Equatable {
  final bool success;
  final String? message;
  final UserModel? user;

  const AuthResult({
    required this.success,
    this.message,
    this.user,
  });

  @override
  List<Object?> get props => [success, message, user];
}
