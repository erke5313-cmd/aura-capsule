import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';

enum CatalogStatus { loading, success, error }

class CatalogProvider extends ChangeNotifier {
  final ApiService _apiService;

  CatalogStatus _status = CatalogStatus.loading;
  List<Product> _allProducts = [];
  String _errorMessage = '';
  String _selectedCategory = 'all';
  String _searchQuery = '';
  Timer? _debounceTimer;

  CatalogProvider(this._apiService);

  CatalogStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<Product> get filteredProducts {
    return _allProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'all' || product.category == _selectedCategory;

      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          product.title.toLowerCase().contains(query) ||
          product.brand.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);

      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> loadCatalog() async {
    _status = CatalogStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _allProducts = await _apiService.fetchCapsuleCatalog();
      _status = CatalogStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _status = CatalogStatus.error;
    }
    notifyListeners();
  }

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _searchQuery = value;
      notifyListeners();
    });
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    _searchQuery = '';
    notifyListeners();
  }

  Future<Product> getProductById(int id) async {
    for (final item in _allProducts) {
      if (item.id == id) return item;
    }
    return _apiService.fetchProductById(id);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
