import "../api/api_client.dart";
import "../config/endpoints.dart";
import "../models/user_model.dart";

class AdminUsersService {
  final ApiClient api;

  AdminUsersService(this.api);

  Future<List<UserModel>> getAllUsers() async {
    final res = await api.dio.get(Endpoints.adminUsers);
    final list = (res.data["users"] as List?) ?? [];
    return list.map((e) => UserModel.fromJson(e)).toList();
  }

  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
    String role = "user",
  }) async {
    final res = await api.dio.post(Endpoints.adminUsers, data: {
      "name": name,
      "email": email,
      "password": password,
      "role": role,
    });
    return UserModel.fromJson(res.data["user"] ?? res.data);
  }

  Future<UserModel> updateUser(
      String id, {
        String? name,
        String? email,
        String? password,
        String? role,
      }) async {
    final payload = <String, dynamic>{};
    if (name != null) payload["name"] = name;
    if (email != null) payload["email"] = email;
    if (password != null && password.isNotEmpty) payload["password"] = password;
    if (role != null) payload["role"] = role;

    final res = await api.dio.put("${Endpoints.adminUsers}/$id", data: payload);
    return UserModel.fromJson(res.data["user"] ?? res.data);
  }

  Future<void> deleteUser(String id) async {
    await api.dio.delete("${Endpoints.adminUsers}/$id");
  }
}
