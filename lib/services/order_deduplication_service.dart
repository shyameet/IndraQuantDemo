import 'dart:async';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'logging_service.dart';

/// Order deduplication service to prevent duplicate orders
class OrderDeduplicationService {
  static final OrderDeduplicationService _instance = OrderDeduplicationService._internal();
  factory OrderDeduplicationService() => _instance;
  OrderDeduplicationService._internal();

  final LoggingService _logger = LoggingService();
  final Map<String, DateTime> _recentOrders = {};
  final Set<String> _processingOrders = {};

  // Configuration
  static const Duration deduplicationWindow = Duration(seconds: 30);
  static const int maxRecentOrders = 1000;

  /// Check if order is duplicate
  bool isDuplicate(String orderHash) {
    final now = DateTime.now();

    // Clean up old entries
    _cleanupOldOrders(now);

    // Check if order was recently sent
    if (_recentOrders.containsKey(orderHash)) {
      final lastSent = _recentOrders[orderHash]!;
      final timeSinceLastSent = now.difference(lastSent);

      if (timeSinceLastSent < deduplicationWindow) {
        _logger.warning(
          'Duplicate order detected',
          context: {
            'orderHash': orderHash,
            'timeSinceLastSent': timeSinceLastSent.inSeconds,
          },
        );
        return true;
      }
    }

    return false;
  }

  /// Check if order is currently being processed
  bool isProcessing(String orderHash) {
    return _processingOrders.contains(orderHash);
  }

  /// Mark order as processing
  void markProcessing(String orderHash) {
    _processingOrders.add(orderHash);
    _logger.debug('Order marked as processing: $orderHash');
  }

  /// Mark order as completed
  void markCompleted(String orderHash) {
    _processingOrders.remove(orderHash);
    _recentOrders[orderHash] = DateTime.now();
    _logger.debug('Order marked as completed: $orderHash');
  }

  /// Mark order as failed
  void markFailed(String orderHash) {
    _processingOrders.remove(orderHash);
    _logger.debug('Order marked as failed: $orderHash');
  }

  /// Generate order hash
  String generateOrderHash({
    required String instrument,
    required String action,
    required int quantity,
    required double price,
  }) {
    final orderData = '$instrument-$action-$quantity-${price.toStringAsFixed(2)}';
    final bytes = utf8.encode(orderData);
    final hash = sha256.convert(bytes);
    return hash.toString().substring(0, 16);
  }

  /// Clean up old orders
  void _cleanupOldOrders(DateTime now) {
    if (_recentOrders.length > maxRecentOrders) {
      final cutoffTime = now.subtract(deduplicationWindow);
      _recentOrders.removeWhere((key, value) => value.isBefore(cutoffTime));
    }
  }

  /// Get statistics
  Map<String, dynamic> getStatistics() {
    return {
      'recentOrders': _recentOrders.length,
      'processingOrders': _processingOrders.length,
      'deduplicationWindowSeconds': deduplicationWindow.inSeconds,
    };
  }

  /// Clear all tracking
  void clear() {
    _recentOrders.clear();
    _processingOrders.clear();
    _logger.info('Order deduplication cleared');
  }
}
