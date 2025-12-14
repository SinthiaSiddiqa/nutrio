import "../api/api_client.dart";
import "../config/endpoints.dart";
import "../models/auth_response.dart";
import "../models/user_model.dart";
import "../storage/auth_storage.dart";

class AuthService {
  final ApiClient api;
  final AuthStorage storage;

  AuthService({required this.api, required this.storage});

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await api.dio.post(Endpoints.register, data: {
      "name": name,
      "email": email,
      "password": password,
    });

    final data = AuthResponse.fromJson(res.data);
    await storage.saveToken(data.token);
    await storage.saveUser(data.user);
    return data;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final res = await api.dio.post(Endpoints.login, data: {
      "email": email,
      "password": password,
    });

    final data = AuthResponse.fromJson(res.data);
    await storage.saveToken(data.token);
    await storage.saveUser(data.user);
    return data;
  }

  Future<UserModel?> me() async {
    final res = await api.dio.get(Endpoints.me);
    final u = res.data["user"];
    return u != null ? UserModel.fromJson(u) : null;
  }
}
