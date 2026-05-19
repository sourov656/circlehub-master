import '../../domain/entities/user_entity.dart';

/// Data-layer model: extends [UserEntity] with JSON serialization.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    super.phone,
    super.studentId,
    super.avatarUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String? ?? 'user',
        phone: json['phone'] as String?,
        studentId: json['student_id'] as String?,
        avatarUrl: json['avatar_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        if (phone != null) 'phone': phone,
        if (studentId != null) 'student_id': studentId,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      };

  /// Converts back to pure domain entity (useful when passing to domain layer).
  UserEntity toEntity() => UserEntity(
        id: id,
        name: name,
        email: email,
        role: role,
        phone: phone,
        studentId: studentId,
        avatarUrl: avatarUrl,
      );
}
