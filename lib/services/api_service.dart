import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String baseUrl = 'https://dummyjson.com';
  static const Duration _requestTimeout = Duration(seconds: 15);

  final http.Client _client;

  Future<List<Product>> fetchProducts({int limit = 30, int skip = 0}) {
    final Uri uri = Uri.parse('$baseUrl/products').replace(
      queryParameters: <String, String>{'limit': '$limit', 'skip': '$skip'},
    );
    return _getProducts(uri);
  }

  Future<List<Product>> searchProducts(String query) {
    final Uri uri = Uri.parse('$baseUrl/products/search').replace(
      queryParameters: <String, String>{'q': query, 'limit': '30'},
    );
    return _getProducts(uri);
  }

  Future<List<Product>> fetchProductsByCategory(String category) {
    final Uri uri = Uri.parse('$baseUrl/products/category/$category').replace(
      queryParameters: <String, String>{'limit': '30'},
    );
    return _getProducts(uri);
  }

  Future<List<Product>> _getProducts(Uri uri) async {
    try {
      final http.Response response = await _client
          .get(uri, headers: <String, String>{'Accept': 'application/json'})
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Could not load data from the server (status code ${response.statusCode}).',
        );
      }

      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('The server returned an unexpected data format.');
      }

      final Object? rawProducts = decoded['products'];
      if (rawProducts is! List) {
        throw const ApiException('The server response did not contain a product list.');
      }

      return rawProducts
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(growable: false);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'The request timed out. Check your connection and try again.',
      );
    } on SocketException {
      throw const ApiException(
        'No internet connection. Check your network and try again.',
      );
    } on FormatException {
      throw const ApiException('Could not read the server response. Please try again.');
    } catch (error) {
      throw ApiException('An unexpected error occurred: $error');
    }
  }

  void dispose() {
    _client.close();
  }
}
