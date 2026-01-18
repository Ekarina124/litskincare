// lib/models/variation_option_model.dart
class VariationOptionModel {
  final String id;
  final String name;
  final String? imageUrl;

  VariationOptionModel({required this.id, required this.name, this.imageUrl});

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "imageUrl": imageUrl,
    };
  }

  factory VariationOptionModel.fromMap(Map<String, dynamic> m) {
    return VariationOptionModel(
      id: m["id"] ?? '',
      name: m["name"] ?? '',
      imageUrl: m["imageUrl"],
    );
  }
}