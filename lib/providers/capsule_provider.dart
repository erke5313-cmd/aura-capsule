import 'package:flutter/foundation.dart';

import '../models/capsule_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

class CapsuleProvider extends ChangeNotifier {
  final StorageService _storage;
  final List<CapsuleItem> _items;
  String? _vipCode;

  CapsuleProvider(this._storage) : _items = _storage.loadCapsuleItems();

  List<CapsuleItem> get items => List.unmodifiable(_items);

  int get totalPiecesCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotalPrice =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

  String? get vipCode => _vipCode;

  bool get hasVipAccess => _vipCode != null && _vipCode!.isNotEmpty;

  double get vipDiscountAmount => hasVipAccess ? subtotalPrice * 0.15 : 0.0;

  double get finalTotalPrice => subtotalPrice - vipDiscountAmount;

  Future<void> loadSecureVipCode() async {
    _vipCode = await _storage.loadVipStylistCode();
    notifyListeners();
  }

  bool isInCapsule(int productId) {
    return _items.any((item) => item.product.id == productId);
  }

  CapsuleItem? findItem(int productId) {
    for (final item in _items) {
      if (item.product.id == productId) return item;
    }
    return null;
  }

  Future<void> addOrUpdatePiece(Product product, {String? note}) async {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final existing = _items[index];
      _items[index] = existing.copyWith(
        quantity: existing.quantity + 1,
        note: note ?? existing.note,
      );
    } else {
      _items.add(CapsuleItem(product: product, quantity: 1, note: note ?? ''));
    }
    notifyListeners();
    await _storage.saveCapsuleItems(_items);
  }

  Future<void> updateQuantity(int productId, int delta) async {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    final updatedQty = _items[index].quantity + delta;
    if (updatedQty <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: updatedQty);
    }
    notifyListeners();
    await _storage.saveCapsuleItems(_items);
  }

  Future<void> updateNote(int productId, String newNote) async {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    _items[index] = _items[index].copyWith(note: newNote.trim());
    notifyListeners();
    await _storage.saveCapsuleItems(_items);
  }

  Future<void> removePiece(int productId) async {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
    await _storage.saveCapsuleItems(_items);
  }

  Future<void> clearCapsule() async {
    _items.clear();
    notifyListeners();
    await _storage.saveCapsuleItems(_items);
  }

  Future<void> activateVipCode(String rawCode) async {
    final cleaned = rawCode.trim().toUpperCase();
    if (cleaned.isEmpty) return;
    _vipCode = cleaned;
    notifyListeners();
    await _storage.saveVipStylistCode(cleaned);
  }

  Future<void> clearVipCode() async {
    _vipCode = null;
    notifyListeners();
    await _storage.clearVipStylistCode();
  }
}
