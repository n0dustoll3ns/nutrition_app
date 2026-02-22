class User {
  final String createdAt;
  final String email;
  final String firstName;
  final String id;
  final bool isActive;
  final String lastName;
  final String phone;
  final String updatedAt;
  final String username;

  const User({
    required this.createdAt,
    required this.email,
    required this.firstName,
    required this.id,
    required this.isActive,
    required this.lastName,
    required this.phone,
    required this.updatedAt,
    required this.username,
  });

  Map<String, dynamic> toJson() {
    return {
      'createdAt': createdAt,
      'email': email,
      'firstName': firstName,
      'id': id,
      'isActive': isActive,
      'lastName': lastName,
      'phone': phone,
      'updatedAt': updatedAt,
      'username': username,
    };
  }

  factory User.fromJson(Map<String, dynamic> map) {
    return User(
      createdAt: map['createdAt'] ?? '',
      email: map['email'] ?? '',
      firstName: map['firstName'] ?? '',
      id: map['id'] ?? '',
      isActive: map['isActive'] ?? false,
      lastName: map['lastName'] ?? '',
      phone: map['phone'] ?? '',
      updatedAt: map['updatedAt'] ?? '',
      username: map['username'] ?? '',
    );
  }
}
