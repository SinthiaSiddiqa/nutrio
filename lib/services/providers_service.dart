import "dart:io";
import "package:dio/dio.dart";
import "../api/api_client.dart";
import "../config/endpoints.dart";
import "../models/provider_model.dart";

class ProvidersService {
  final ApiClient api;

  ProvidersService(this.api);

  /// ✅ Supports:
  /// GET /api/providers
  /// GET /api/providers?type=doctor
  /// GET /api/providers?type=counselor&search=dhaka
  /// GET /api/providers?location=dhaka&specialist=cardio
  Future<List<ProviderModel>> getProviders({
    String? type,
    String? search,
    String? location,
    String? specialist,
  }) async {
    final res = await api.dio.get(
      Endpoints.providers,
      queryParameters: {
        if (type != null && type.trim().isNotEmpty) "type": type.trim(),
        if (search != null && search.trim().isNotEmpty) "search": search.trim(),
        if (location != null && location.trim().isNotEmpty)
          "location": location.trim(),
        if (specialist != null && specialist.trim().isNotEmpty)
          "specialist": specialist.trim(),
      },
    );

    final list = (res.data["providers"] as List?) ?? [];
    return list.map((e) => ProviderModel.fromJson(e)).toList();
  }

  Future<ProviderModel> createProvider({
    required String name,
    required String type,
    required String specialist,
    required String location,
    required File imageFile,
  }) async {
    final form = FormData.fromMap({
      "name": name,
      "type": type,
      "specialist": specialist,
      "location": location,
      "image": await MultipartFile.fromFile(imageFile.path),
    });

    final res = await api.dio.post(
      Endpoints.providers,
      data: form,
      options: Options(contentType: "multipart/form-data"),
    );

    return ProviderModel.fromJson(res.data["provider"] ?? res.data);
  }

  Future<ProviderModel> updateProvider(
      String id, {
        String? name,
        String? type,
        String? specialist,
        String? location,
        File? imageFile,
      }) async {
    final map = <String, dynamic>{};

    if (name != null) map["name"] = name;
    if (type != null) map["type"] = type;
    if (specialist != null) map["specialist"] = specialist;
    if (location != null) map["location"] = location;

    if (imageFile != null) {
      map["image"] = await MultipartFile.fromFile(imageFile.path);
    }

    final form = FormData.fromMap(map);

    final res = await api.dio.put(
      "${Endpoints.providers}/$id",
      data: form,
      options: Options(contentType: "multipart/form-data"),
    );

    return ProviderModel.fromJson(res.data["provider"] ?? res.data);
  }

  Future<void> deleteProvider(String id) async {
    await api.dio.delete("${Endpoints.providers}/$id");
  }
}
