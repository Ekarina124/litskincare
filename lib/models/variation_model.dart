// lib/models/variation_model.dart
import 'variation_option_model.dart';

class VariationModel {
  final String id;
  final String? name;
  final List<VariationOptionModel> options;

  VariationModel({
    required this.id,
    this.name,
    required this.options,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "options": options.map((o) => o.toMap()).toList(),
    };
  }

  factory VariationModel.fromMap(Map<String, dynamic> m) {
    return VariationModel(
      id: m["id"] ?? '',
      name: m["name"],
      options: (m["options"] as List? ?? []).map((o) => VariationOptionModel.fromMap(Map<String, dynamic>.from(o))).toList(),
    );
  }
}