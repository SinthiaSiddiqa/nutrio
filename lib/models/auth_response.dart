import "user_model.dart";

class AuthResponse {
  final String token;
  final UserModel user;

  AuthResponse({required this.token, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: (json["token"] ?? "").toString(),
      user: UserModel.fromJson(json["user"] ?? {}),
    );
  }
}
