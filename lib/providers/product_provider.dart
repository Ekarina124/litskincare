// lib/providers/product_provider.dart
// (tetap import dan kode lainnya sama seperti sebelumnya)
import 'package:flutter/foundation.dart';
import '../models/variation_model.dart';
import '../models/variation_combination_model.dart';
import '../models/product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductProvider with ChangeNotifier {
  // internal fields (single source of truth)
  String _productName = '';
  String _productShortName = '';
  String _description = '';
  String _category = 'kosmetik';

  // bahan & cara pakai (internal names)
  String _bahan = '';
  String _caraPenggunaan = '';

  final List<VariationModel> _variations = [];
  final List<VariationCombinationModel> _combinations = [];

  // ----- getters (primary) -----
  String get productName => _productName;
  String get productShortName => _productShortName;
  String get description => _description;
  String get category => _category;

  String get bahan => _bahan;
  String get caraPenggunaan => _caraPenggunaan;

  List<VariationModel> get variations => List.unmodifiable(_variations);
  List<VariationCombinationModel> get combinations => List.unmodifiable(_combinations);

  // ----- aliases for existing UI code (keep backward compatibility) -----
  String get ingredients => _bahan;
  String get howToUse => _caraPenggunaan;

  void setIngredients(String v) => setBahan(v);
  void setHowToUse(String v) => setCaraPenggunaan(v);
  // ------------------------------------------------------------------------

  // ----- setters / mutators (primary) -----
  void setProductName(String v) { _productName = v; notifyListeners(); }
  void setShortName(String v) { _productShortName = v; notifyListeners(); }
  void setDescription(String v) { _description = v; notifyListeners(); }
  void setCategory(String v) { _category = v; notifyListeners(); }

  void setBahan(String v) { _bahan = v; notifyListeners(); }
  void setCaraPenggunaan(String v) { _caraPenggunaan = v; notifyListeners(); }

  // variations
  void setVariations(List<VariationModel> vs) {
    _variations
      ..clear()
      ..addAll(vs);
    _rebuildCombinations();
    notifyListeners();
  }

  void addVariation(VariationModel v) {
    _variations.add(v);
    _rebuildCombinations();
    notifyListeners();
  }

  void removeVariationById(String id) {
    _variations.removeWhere((v) => v.id == id);
    _rebuildCombinations();
    notifyListeners();
  }

  // replace combos explicitly
  void setCombinations(List<VariationCombinationModel> combos) {
    _combinations
      ..clear()
      ..addAll(combos);
    notifyListeners();
  }

  // update price/stock for a combination
  void updateCombinationPriceStock(String comboId, {num? price, int? stock}) {
    final idx = _combinations.indexWhere((c) => c.id == comboId);
    if (idx == -1) return;
    final old = _combinations[idx];
    final updated = old.copyWith(price: price ?? old.price, stock: stock ?? old.stock);
    _combinations[idx] = updated;
    notifyListeners();
  }

  // <-- FIXED: gunakan named parameters sesuai ProductModel -->
  ProductModel toModel({
    String id = '',
    String ownerId = '',
    List<String>? images,
    bool draft = true,
    num price = 0,
    int stock = 0,
  }) {
    return ProductModel(
      id: id.isEmpty ? '' : id,
      ownerId: ownerId,
      name: _productName,
      subName: _productShortName,
      description: _description,
      category: _category,
      images: images ?? [],
      variations: _variations.map((v) => v).toList(),
      combinations: _combinations.map((c) => c).toList(),
      draft: draft,
      createdAt: Timestamp.now(),
      price: price,
      stock: stock,
      // <-- gunakan nama yang ada di ProductModel -->
      ingredients: _bahan,
      howToUse: _caraPenggunaan,
    );
  }

  // reset provider
  void resetAll() {
    _productName = '';
    _productShortName = '';
    _description = '';
    _category = 'kosmetik';
    _bahan = '';
    _caraPenggunaan = '';
    _variations.clear();
    _combinations.clear();
    notifyListeners();
  }

  // internal: build cartesian product combinations
  void _rebuildCombinations() {
    _combinations.clear();
    if (_variations.isEmpty) return;

    List<_CombBuilder> builders = [ _CombBuilder() ];

    for (final v in _variations) {
      final next = <_CombBuilder>[];
      for (final b in builders) {
        for (final opt in v.options) {
          final nb = b.clone();
          nb.add(v.name ?? '', opt.name, opt.id);
          next.add(nb);
        }
      }
      builders = next;
    }

    for (final b in builders) {
      final id = DateTime.now().millisecondsSinceEpoch.toString() + "_" + b.ids.join("_");
      final label = b.labels.join(" / ");
      final vc = VariationCombinationModel(
        id: id,
        label: label,
        optionLabel: label,
        optionNames: List<String>.from(b.names),
        optionIds: List<String>.from(b.ids),
        price: 0,
        stock: 0,
      );
      _combinations.add(vc);
    }
  }
}

class _CombBuilder {
  final List<String> names = [];
  final List<String> ids = [];
  final List<String> labels = [];

  void add(String variationName, String optionName, String optionId) {
    names.add(optionName);
    ids.add(optionId);
    labels.add(optionName);
  }

  _CombBuilder clone() {
    final c = _CombBuilder();
    c.names.addAll(names);
    c.ids.addAll(ids);
    c.labels.addAll(labels);
    return c;
  }
}