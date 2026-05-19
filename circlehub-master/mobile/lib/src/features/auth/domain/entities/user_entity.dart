import 'package:equatable/equatable.dart';

/// Domain entity representing an authenticated user.
///
/// Intentionally simple — no serialization logic here.
/// Serialization lives in [UserModel] (data layer).
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.studentId,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? studentId;
  final String? avatarUrl;

  bool get isAdmin => role == 'admin' || role == 'super_admin';

  @override
  List<Object?> get props =>
      [id, name, email, role, phone, studentId, avatarUrl];
}
