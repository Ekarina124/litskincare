// lib/models/product_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'variation_model.dart';
import 'variation_combination_model.dart';

class ProductModel {
  final String id;
  final String storeId;
  final String ownerId;
  final String name;
  final String subName;
  final String description;
  final String category;
  final List<String> images;
  final List<VariationModel> variations;
  final List<VariationCombinationModel> combinations;
  final bool draft;
  final String stockStatus;
  final Timestamp? createdAt;

  // NEW fields
  final num price;
  final int stock;

  // NEW textual fields requested: bahan & cara penggunaan
  final String ingredients; // maps to Firestore key "bahan"
  final String howToUse;    // maps to Firestore key "caraPenggunaan"

  ProductModel({
    required this.id,
    this.storeId = "",
    this.ownerId = "",
    required this.name,
    required this.subName,
    required this.description,
    required this.category,
    required this.images,
    required this.variations,
    required this.combinations,
    required this.draft,
    this.stockStatus = "draft",
    this.createdAt,
    this.price = 0,
    this.stock = 0,
    this.ingredients = "",
    this.howToUse = "",
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "storeId": storeId,
      "ownerId": ownerId,
      "name": name,
      "subName": subName,
      "description": description,
      "category": category,
      "images": images,
      "variations": variations.map((v) => v.toMap()).toList(),
      "combinations": combinations.map((c) => c.toMap()).toList(),
      "draft": draft,
      "stockStatus": stockStatus,
      "createdAt": createdAt,
      "price": price,
      "stock": stock,
      // localized keys
      "bahan": ingredients,
      "caraPenggunaan": howToUse,
    }..removeWhere((key, value) => value == null);
  }

  factory ProductModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // parse helpers
    num parsePrice(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v;
      if (v is String) {
        final p = num.tryParse(v.replaceAll(RegExp(r'[^\d.]'), ''));
        return p ?? 0;
      }
      return 0;
    }

    int parseStock(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
      return 0;
    }

    List<String> readImages(dynamic v) {
      try {
        if (v == null) return [];
        if (v is List) return v.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
        if (v is String && v.isNotEmpty) return [v];
      } catch (_) {}
      return [];
    }

    List<VariationModel> readVariations(dynamic v) {
      final out = <VariationModel>[];
      try {
        if (v == null) return out;
        if (v is List) {
          for (final e in v) {
            try {
              if (e is VariationModel) {
                out.add(e);
              } else if (e is Map<String, dynamic>) {
                out.add(VariationModel.fromMap(e));
              } else if (e is DocumentSnapshot) {
                final map = e.data() as Map<String, dynamic>? ?? {};
                out.add(VariationModel.fromMap(map));
              } // else ignore unknown entry
            } catch (_) {
              // ignore malformed variation entry
            }
          }
        }
      } catch (_) {}
      return out;
    }

    List<VariationCombinationModel> readCombinations(dynamic v) {
      final out = <VariationCombinationModel>[];
      try {
        if (v == null) return out;
        if (v is List) {
          for (final e in v) {
            try {
              if (e is VariationCombinationModel) {
                out.add(e);
              } else if (e is Map<String, dynamic>) {
                out.add(VariationCombinationModel.fromMap(e));
              } else if (e is DocumentSnapshot) {
                final map = e.data() as Map<String, dynamic>? ?? {};
                out.add(VariationCombinationModel.fromMap(map));
              } // else ignore unknown entry
            } catch (_) {
              // ignore malformed combination entry
            }
          }
        }
      } catch (_) {}
      return out;
    }

    final createdAtRaw = data["createdAt"];
    final Timestamp? createdAt =
    createdAtRaw is Timestamp ? createdAtRaw : null;


    return ProductModel(
      id: doc.id,
      storeId: (data["storeId"] ?? "") as String,
      ownerId: (data["ownerId"] ?? "") as String,
      name: (data["name"] ?? "") as String,
      subName: (data["subName"] ?? "") as String,
      description: (data["description"] ?? "") as String,
      category: (data["category"] ?? "") as String,
      images: readImages(data["images"] ?? data["imageUrl"]),
      variations: readVariations(data["variations"]),
      combinations: readCombinations(data["combinations"]),
      draft: (data["draft"] is bool) ? data["draft"] as bool : (data["draft"] == null ? true : false),
      stockStatus: (data["stockStatus"] ?? "draft") as String,
      createdAt: createdAt,
      price: parsePrice(data["price"]),
      stock: parseStock(data["stock"]),
      ingredients: (data["bahan"] ?? data["ingredients"] ?? "")?.toString() ?? "",
      howToUse: (data["caraPenggunaan"] ?? data["howToUse"] ?? "")?.toString() ?? "",
    );
  }

  ProductModel copyWith({
    String? id,
    String? storeId,
    String? ownerId,
    String? name,
    String? subName,
    String? description,
    String? category,
    List<String>? images,
    List<VariationModel>? variations,
    List<VariationCombinationModel>? combinations,
    bool? draft,
    String? stockStatus,
    Timestamp? createdAt,
    num? price,
    int? stock,
    String? ingredients,
    String? howToUse,
  }) {
    return ProductModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      subName: subName ?? this.subName,
      description: description ?? this.description,
      category: category ?? this.category,
      images: images ?? this.images,
      variations: variations ?? this.variations,
      combinations: combinations ?? this.combinations,
      draft: draft ?? this.draft,
      stockStatus: stockStatus ?? this.stockStatus,
      createdAt: createdAt ?? this.createdAt,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      ingredients: ingredients ?? this.ingredients,
      howToUse: howToUse ?? this.howToUse,
    );
  }
}