import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final data = (json['user'] is Map<String, dynamic>)
        ? json['user'] as Map<String, dynamic>
        : json;
    return UserModel(
      id: '${data['id'] ?? ''}',
      name: '${data['name'] ?? ''}',
      email: '${data['email'] ?? ''}',
    );
  }
}
