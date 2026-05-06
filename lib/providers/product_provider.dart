import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/product.dart';
import '../models/stock_log.dart';

class ProductProvider with ChangeNotifier {
  late Box<Product> _productBox;
  late Box<StockLog> _logBox;
  List<Product> _products = [];
  List<StockLog> _logs = [];

  ProductProvider() {
    _init();
  }

  Future<void> _init() async {
    _productBox = await Hive.openBox<Product>('products');
    _logBox = await Hive.openBox<StockLog>('logs');
    loadProducts();
    loadLogs();
  }

  List<Product> get products => _products;
  List<StockLog> get logs => _logs;

  void loadProducts() {
    _products = _productBox.values.toList();
    notifyListeners();
  }

  void loadLogs() {
    _logs = _logBox.values.toList();
    notifyListeners();
  }

  // ── Product CRUD ──────────────────────────────────────────────

  void addProduct(Product product) {
    _productBox.put(product.id, product);
    loadProducts();
  }

  void updateProduct(Product product) {
    _productBox.put(product.id, product);
    loadProducts();
  }

  void deleteProduct(String id) {
    _productBox.delete(id);
    loadProducts();
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Stock Update with Validation ──────────────────────────────

  /// Returns 'success' or an error message string.
  String addStockLog(StockLog log) {
    Product? product = _productBox.get(log.productId);
    if (product == null) return 'Product not found';

    int newQuantity;
    if (log.type == 'in') {
      newQuantity = product.quantity + log.quantity;
    } else {
      newQuantity = product.quantity - log.quantity;
      if (newQuantity < 0) {
        return 'Insufficient stock. Available: ${product.quantity}';
      }
    }

    // Save the log
    _logBox.put(log.id, log);
    loadLogs();

    // Update product quantity
    Product updated = Product(
      id: product.id,
      name: product.name,
      category: product.category,
      quantity: newQuantity,
      minThreshold: product.minThreshold,
    );
    updateProduct(updated);

    return 'success';
  }

  // ── Stock Status Queries ──────────────────────────────────────

  /// Products where 0 < quantity <= minThreshold
  List<Product> getLowStockProducts() {
    return _products
        .where((p) => p.quantity <= p.minThreshold && p.quantity > 0)
        .toList();
  }

  /// Products where quantity == 0
  List<Product> getCriticalStockProducts() {
    return _products.where((p) => p.quantity == 0).toList();
  }

  List<Product> getOutOfStockProducts() {
    return _products.where((p) => p.quantity == 0).toList();
  }

  /// All products that need attention (low + critical)
  List<Product> getAlertProducts() {
    return _products.where((p) => p.quantity <= p.minThreshold).toList();
  }

  /// Normal stock products
  List<Product> getNormalStockProducts() {
    return _products.where((p) => p.quantity > p.minThreshold).toList();
  }

  // ── Recently Updated ──────────────────────────────────────────

  /// Returns products that were most recently involved in stock logs.
  List<Product> getRecentlyUpdatedProducts({int limit = 5}) {
    final recentLogs = List<StockLog>.from(_logs)
      ..sort((a, b) => b.date.compareTo(a.date));

    final seen = <String>{};
    final result = <Product>[];

    for (final log in recentLogs) {
      if (seen.contains(log.productId)) continue;
      seen.add(log.productId);
      final product = getProductById(log.productId);
      if (product != null) result.add(product);
      if (result.length >= limit) break;
    }

    return result;
  }

  /// Returns the N most recent stock logs, sorted newest first.
  List<StockLog> getRecentLogs({int limit = 10}) {
    final sorted = List<StockLog>.from(_logs)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList();
  }

  /// Get the most recent log for a given product
  StockLog? getLastLogForProduct(String productId) {
    final productLogs = _logs.where((l) => l.productId == productId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return productLogs.isNotEmpty ? productLogs.first : null;
  }

  // ── Search & Filter ───────────────────────────────────────────

  List<Product> searchProducts(String query, String category, String status) {
    List<Product> filtered = _products;
    if (query.isNotEmpty) {
      filtered = filtered
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    if (category.isNotEmpty) {
      filtered = filtered.where((p) => p.category == category).toList();
    }
    if (status == 'Low') {
      filtered = filtered
          .where((p) => p.quantity <= p.minThreshold && p.quantity > 0)
          .toList();
    } else if (status == 'Out of stock') {
      filtered = filtered.where((p) => p.quantity == 0).toList();
    } else if (status == 'Available') {
      filtered = filtered.where((p) => p.quantity > p.minThreshold).toList();
    }
    return filtered;
  }

  List<String> getCategories() {
    return _products.map((p) => p.category).toSet().toList();
  }
}
