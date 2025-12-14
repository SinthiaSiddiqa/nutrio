class ProviderModel {
  final String id;
  final String name;
  final String type; // doctor | counselor
  final String specialist;
  final String location;
  final String imageUrl;

  ProviderModel({
    required this.id,
    required this.name,
    required this.type,
    required this.specialist,
    required this.location,
    required this.imageUrl,
  });

  // ✅ Safely convert any JSON value to a clean String
  static String _s(dynamic v) {
    if (v == null) return "";
    final str = v.toString();
    if (str == "null" || str == "undefined") return "";
    return str;
  }

  // ✅ Normalize provider type to prevent mismatch
  static String normalizeType(dynamic raw) {
    final t = _s(raw).toLowerCase().trim();

    if (t.isEmpty) return "doctor"; // fallback

    if (t == "doctor" || t.contains("doc") || t == "dr") return "doctor";

    if (t == "counselor" ||
        t == "counsellor" ||
        t == "courselor" ||
        t == "couselor" ||
        t.contains("counsel") ||
        t.contains("psych") ||
        t.contains("therap")) {
      return "counselor";
    }

    return t;
  }

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: _s(json["_id"] ?? json["id"]).trim(),
      name: _s(json["name"]).trim(),
      type: normalizeType(json["type"]),
      specialist: _s(json["specialist"]).trim(),
      location: _s(json["location"]).trim(),
      imageUrl: _s(json["imageUrl"]).trim(),
    );
  }
}
