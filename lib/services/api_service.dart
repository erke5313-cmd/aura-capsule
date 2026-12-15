import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com';
  static const List<String> capsuleCategories = [
    'womens-bags',
    'womens-jewellery',
    'sunglasses',
    'womens-dresses',
    'womens-shoes',
  ];

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Product>> fetchCapsuleCatalog() async {
    try {
      final responses = await Future.wait(
        capsuleCategories.map(
          (category) => _client
              .get(Uri.parse('$_baseUrl/products/category/$category'))
              .timeout(const Duration(seconds: 10)),
        ),
      );

      final List<Product> allProducts = [];

      for (final response in responses) {
        if (response.statusCode != 200) {
          throw ApiException(
            'Server returned status ${response.statusCode}. Please try again.',
          );
        }
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final items = decoded['products'] as List<dynamic>? ?? [];
        allProducts.addAll(
          items.map((e) => Product.fromJson(e as Map<String, dynamic>)),
        );
      }

      if (allProducts.isEmpty) {
        throw const ApiException('No capsule pieces found.');
      }

      return allProducts;
    } on SocketException {
      throw const ApiException(
        'No internet connection. Turn on Wi-Fi or mobile data and tap Retry.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Connection timed out. Check your network and tap Retry.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Network error while loading AURA Capsule catalog.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e');
    }
  }

  Future<Product> fetchProductById(int id) async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/products/$id'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw ApiException('Piece #$id was not found.');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return Product.fromJson(decoded);
    } on SocketException {
      throw const ApiException('No internet connection.');
    } on TimeoutException {
      throw const ApiException('Connection timed out.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Could not load piece #$id.');
    }
  }
}
