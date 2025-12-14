class UserModel {
  final String id;
  final String? name;
  final String email;
  final String role;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.name,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json["id"] ?? json["_id"] ?? "").toString(),
      name: json["name"]?.toString(),
      email: (json["email"] ?? "").toString(),
      role: (json["role"] ?? "user").toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "role": role,
  };
}
