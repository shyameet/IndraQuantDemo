import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// NinjaTrader API Service for live order execution
/// Connects to NinjaTrader via HTTP API for MNQ and MES micro futures
class NinjaTraderService {
  // NinjaTrader API endpoint (default local installation)
  static const String _baseUrl = 'http://localhost:8080';
  
  // Track daily trade counts
  final Map<String, int> _dailyTradeCounts = {
    'MNQ': 0,
    'MES': 0,
  };
  
  // Max trades per instrument per day
  static const int maxTradesPerDay = 3;
  
  // Order tracking
  final List<OrderLog> _orderLogs = [];
  final _orderLogController = StreamController<OrderLog>.broadcast();
  
  Stream<OrderLog> get orderLogStream => _orderLogController.stream;
  List<OrderLog> get orderLogs => List.unmodifiable(_orderLogs);

  /// Check if we can place more trades today for this instrument
  bool canTrade(String instrument) {
    final count = _dailyTradeCounts[instrument] ?? 0;
    return count < maxTradesPerDay;
  }

  /// Get remaining trades for instrument
  int getRemainingTrades(String instrument) {
    final count = _dailyTradeCounts[instrument] ?? 0;
    return maxTradesPerDay - count;
  }

  /// Place market order via NinjaTrader API - REAL CONNECTION ONLY
  Future<OrderResult> placeMarketOrder({
    required String instrument, // 'MNQ' or 'MES'
    required String action, // 'BUY' or 'SELL'
    required String signalReason,
  }) async {
    print('\n=== PLACING ORDER ===');
    print('Instrument: $instrument');
    print('Action: $action');
    print('Reason: $signalReason');
    
    // Check if we can trade
    if (!canTrade(instrument)) {
      final message = 'Max trades reached for $instrument today (${_dailyTradeCounts[instrument]}/$maxTradesPerDay)';
      print('❌ $message');
      return OrderResult(
        success: false,
        message: message,
        orderId: null,
      );
    }

    try {
      // Prepare order request for NinjaTrader
      final orderRequest = {
        'instrument': instrument,
        'action': action,
        'quantity': 1, // 1 micro contract
        'orderType': 'MARKET',
        'account': 'Sim101', // NinjaTrader SIM account
        'timestamp': DateTime.now().toIso8601String(),
      };

      print('📤 Sending order to NinjaTrader...');
      print('   Endpoint: $_baseUrl/order');
      print('   Request: ${jsonEncode(orderRequest)}');

      // Send order to NinjaTrader API - REAL CONNECTION REQUIRED
      final response = await http.post(
        Uri.parse('$_baseUrl/order'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(orderRequest),
      ).timeout(const Duration(seconds: 10));

      print('📥 Response received: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final orderId = data['orderId'] ?? data['OrderId'] ?? 'NT_${DateTime.now().millisecondsSinceEpoch}';
        
        print('✅ Order sent successfully to NinjaTrader!');
        print('   Order ID: $orderId');
        
        // Increment trade count
        _dailyTradeCounts[instrument] = (_dailyTradeCounts[instrument] ?? 0) + 1;
        
        // Log the order
        final orderLog = OrderLog(
          timestamp: DateTime.now(),
          instrument: instrument,
          action: action,
          orderId: orderId,
          status: 'SENT',
          message: 'Order sent to NinjaTrader - Awaiting fill',
          signalReason: signalReason,
        );
        
        _orderLogs.add(orderLog);
        _orderLogController.add(orderLog);
        
        // Wait for fill confirmation from NinjaTrader
        // In production, this would come from NinjaTrader's callback/webhook
        _checkOrderStatus(orderId, instrument, action);
        
        return OrderResult(
          success: true,
          message: 'Order placed successfully',
          orderId: orderId,
        );
      } else {
        print('❌ Order rejected by NinjaTrader: HTTP ${response.statusCode}');
        print('   Response: ${response.body}');
        
        return OrderResult(
          success: false,
          message: 'NinjaTrader rejected order: ${response.statusCode} - ${response.body}',
          orderId: null,
        );
      }
    } catch (e) {
      print('❌ CRITICAL ERROR: Cannot connect to NinjaTrader!');
      print('   Error: $e');
      print('   Endpoint: $_baseUrl/order');
      print('');
      print('⚠️  NINJATRADER CONNECTION REQUIRED!');
      print('   Please ensure:');
      print('   1. NinjaTrader is running');
      print('   2. API is enabled in NinjaTrader');
      print('   3. Endpoint is correct: $_baseUrl');
      print('');
      
      return OrderResult(
        success: false,
        message: 'Cannot connect to NinjaTrader: $e',
        orderId: null,
      );
    }
  }

  /// Check order status from NinjaTrader (polling method)
  /// In production, use NinjaTrader's callback/webhook for real-time updates
  void _checkOrderStatus(String orderId, String instrument, String action) {
    // Poll for order status every 2 seconds for up to 30 seconds
    int attempts = 0;
    const maxAttempts = 15;
    
    Timer.periodic(const Duration(seconds: 2), (timer) async {
      attempts++;
      
      try {
        print('🔍 Checking order status... (attempt $attempts/$maxAttempts)');
        
        final response = await http.get(
          Uri.parse('$_baseUrl/order/$orderId'),
          headers: {'Accept': 'application/json'},
        ).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final status = data['status'] ?? data['Status'] ?? 'UNKNOWN';
          
          print('📊 Order status: $status');
          
          if (status == 'FILLED' || status == 'Filled') {
            timer.cancel();
            
            print('\n=== FILL CONFIRMATION FROM NINJATRADER ===');
            print('Order ID: $orderId');
            print('Instrument: $instrument');
            print('Action: $action');
            print('Status: FILLED');
            print('Fill Price: ${data['fillPrice'] ?? 'N/A'}');
            
            final fillLog = OrderLog(
              timestamp: DateTime.now(),
              instrument: instrument,
              action: action,
              orderId: orderId,
              status: 'FILLED',
              message: 'Order filled by NinjaTrader at ${data['fillPrice'] ?? 'market price'}',
              signalReason: 'Fill confirmation from NinjaTrader',
            );
            
            _orderLogs.add(fillLog);
            _orderLogController.add(fillLog);
          } else if (status == 'REJECTED' || status == 'Rejected' || status == 'CANCELLED') {
            timer.cancel();
            
            print('❌ Order rejected/cancelled by NinjaTrader');
            
            final rejectLog = OrderLog(
              timestamp: DateTime.now(),
              instrument: instrument,
              action: action,
              orderId: orderId,
              status: 'REJECTED',
              message: 'Order rejected by NinjaTrader: ${data['message'] ?? 'Unknown reason'}',
              signalReason: 'Rejection from NinjaTrader',
            );
            
            _orderLogs.add(rejectLog);
            _orderLogController.add(rejectLog);
          }
        }
      } catch (e) {
        print('⚠️ Error checking order status: $e');
      }
      
      // Stop after max attempts
      if (attempts >= maxAttempts) {
        timer.cancel();
        print('⏱️ Order status check timeout - stopped polling');
        
        final timeoutLog = OrderLog(
          timestamp: DateTime.now(),
          instrument: instrument,
          action: action,
          orderId: orderId,
          status: 'PENDING',
          message: 'Order status unknown - check NinjaTrader manually',
          signalReason: 'Status check timeout',
        );
        
        _orderLogs.add(timeoutLog);
        _orderLogController.add(timeoutLog);
      }
    });
  }

  /// Reset daily trade counts (call at start of new trading day)
  void resetDailyCounts() {
    _dailyTradeCounts.clear();
    _dailyTradeCounts['MNQ'] = 0;
    _dailyTradeCounts['MES'] = 0;
    print('📊 Daily trade counts reset');
  }

  /// Test connection to NinjaTrader
  Future<bool> testConnection() async {
    print('\n🔌 Testing NinjaTrader connection...');
    print('   Endpoint: $_baseUrl');
    
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        print('✅ NinjaTrader connected successfully!');
        print('   Response: ${response.body}');
        return true;
      } else {
        print('⚠️ NinjaTrader responded with status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Cannot connect to NinjaTrader!');
      print('   Error: $e');
      print('   Endpoint: $_baseUrl');
      print('');
      print('⚠️  Please ensure:');
      print('   1. NinjaTrader is running');
      print('   2. API/HTTP server is enabled');
      print('   3. Endpoint is correct');
      return false;
    }
  }

  /// Get trade statistics
  Map<String, dynamic> getTradeStats() {
    return {
      'MNQ_trades': _dailyTradeCounts['MNQ'] ?? 0,
      'MES_trades': _dailyTradeCounts['MES'] ?? 0,
      'MNQ_remaining': getRemainingTrades('MNQ'),
      'MES_remaining': getRemainingTrades('MES'),
      'total_orders': _orderLogs.length,
    };
  }

  void dispose() {
    _orderLogController.close();
  }
}

/// Order result from NinjaTrader
class OrderResult {
  final bool success;
  final String message;
  final String? orderId;

  OrderResult({
    required this.success,
    required this.message,
    this.orderId,
  });
}

/// Order log entry
class OrderLog {
  final DateTime timestamp;
  final String instrument;
  final String action;
  final String orderId;
  final String status; // SENT, FILLED, REJECTED, etc.
  final String message;
  final String signalReason;

  OrderLog({
    required this.timestamp,
    required this.instrument,
    required this.action,
    required this.orderId,
    required this.status,
    required this.message,
    required this.signalReason,
  });

  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }
}
