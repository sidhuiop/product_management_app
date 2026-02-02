import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Product> _products = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _currentSkip = 0;
  int _total = 0;
  final int _limit = 10;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _products.length < _total;

  Future<void> fetchProducts({bool refresh = false}) async {
    if (refresh) {
      _currentSkip = 0;
      _products = [];
    }

    if (_isLoading || _isLoadingMore) return;

    if (_currentSkip == 0) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getProducts(
        limit: _limit,
        skip: _currentSkip,
      );

      if (refresh) {
        _products = response.products;
      } else {
        _products.addAll(response.products);
      }

      _total = response.total;
      _currentSkip += _limit;
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<Product?> getProductDetails(int id) async {
    try {
      return await _apiService.getProduct(id);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> addProduct({
    required String title,
    required double price,
    required String description,
    required String category,
    String? imageUrl,
  }) async {
    try {
      final product = await _apiService.addProduct(
        title: title,
        price: price,
        description: description,
        category: category,
        imageUrl: imageUrl,
      );
      _products.insert(0, product);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct({
    required int id,
    required String title,
    required double price,
    required String description,
    required String category,
    String? imageUrl,
  }) async {
    try {
      final updatedProduct = await _apiService.updateProduct(
        id: id,
        title: title,
        price: price,
        description: description,
        category: category,
        imageUrl: imageUrl,
      );

      final index = _products.indexWhere((p) => p.id == id);
      if (index != -1) {
        _products[index] = updatedProduct;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      await _apiService.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _apiService.searchProducts(query);
      return response.products;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }
}