// lib/models/variation_combination_model.dart
class VariationCombinationModel {
  final String id;
  final String? label; // generic label
  final String? optionLabel; // optional custom label
  final List<String>? optionNames;
  final List<String>? optionIds;
  final num? price;
  final int? stock;
  final String? imageUrl;
  final String? optionNamesJoined;

  VariationCombinationModel({
    required this.id,
    this.label,
    this.optionLabel,
    this.optionNames,
    this.optionIds,
    this.price,
    this.stock,
    this.imageUrl,
  }) : optionNamesJoined = (optionNames != null ? optionNames.join(" / ") : null);

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "label": label,
      "optionLabel": optionLabel,
      "optionNames": optionNames ?? [],
      "optionIds": optionIds ?? [],
      "price": price ?? 0,
      "stock": stock ?? 0,
      "imageUrl": imageUrl,
    };
  }

  factory VariationCombinationModel.fromMap(Map<String, dynamic> m) {
    return VariationCombinationModel(
      id: m["id"] ?? '',
      label: m["label"],
      optionLabel: m["optionLabel"],
      optionNames: (m["optionNames"] as List? ?? []).map((e) => e.toString()).toList(),
      optionIds: (m["optionIds"] as List? ?? []).map((e) => e.toString()).toList(),
      price: (m["price"] is num) ? m["price"] : num.tryParse((m["price"] ?? 0).toString()),
      stock: (m["stock"] is int) ? m["stock"] : int.tryParse((m["stock"] ?? 0).toString()),
      imageUrl: m["imageUrl"],
    );
  }

  VariationCombinationModel copyWith({
    String? id,
    String? label,
    String? optionLabel,
    List<String>? optionNames,
    List<String>? optionIds,
    num? price,
    int? stock,
    String? imageUrl,
  }) {
    return VariationCombinationModel(
      id: id ?? this.id,
      label: label ?? this.label,
      optionLabel: optionLabel ?? this.optionLabel,
      optionNames: optionNames ?? this.optionNames,
      optionIds: optionIds ?? this.optionIds,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}