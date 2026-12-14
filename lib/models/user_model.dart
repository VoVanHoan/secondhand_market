
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String avatarUrl;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.role = 'user',
    this.avatarUrl = '',
  });

  factory UserModel.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    return UserModel(
      uid: documentId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'user',
      avatarUrl: map['avatarUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'avatarUrl': avatarUrl,
    };
  }
}
