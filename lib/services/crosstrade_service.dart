import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

/// CrossTrade Webhook Service for NinjaTrader Integration
/// Sends orders from Flutter app to NinjaTrader via CrossTrade webhook
class CrossTradeService {
  // CrossTrade local API (when add-on is running in NinjaTrader)
  static const String _localApiUrl = 'http://localhost:9000/order'; // Try port 9000 first
  
  // CrossTrade webhook URL (cloud-based)
  static const String _webhookUrl = 'https://app.crosstrade.io/v1/send/xmWeGY7b/n3nBaESwVyBKl2SN_qsjdg';
  
  // Local relay server URL (for web to bypass CORS)
  static const String _relayUrl = 'http://localhost:3000/send-order';
  
  // Use local API by default (change to false to use webhook)
  static const bool _useLocalApi = false; // Using cloud webhook - local API not available
  
  // Your NinjaTrader account name (update if different)
  static const String _account = 'sim101';
  
  // API key (REQUIRED for Manual Trader mode in CrossTrade)
  static const String? _apiKey = '8LTZCcoHZR-pjmHL21y2gbyaUCrQ4GJvXuVkwQoxGZQ';
  
  // Get the appropriate URL based on platform and mode
  String get _targetUrl {
    if (_useLocalApi) {
      // Use local API (CrossTrade add-on in NinjaTrader)
      return kIsWeb ? _relayUrl : _localApiUrl;
    } else {
      // Use cloud webhook
      return kIsWeb ? _relayUrl : _webhookUrl;
    }
  }
  
  final _orderResponseController = StreamController<CrossTradeResponse>.broadcast();
  Stream<CrossTradeResponse> get orderResponseStream => _orderResponseController.stream;
  
  final List<CrossTradeResponse> _orderHistory = [];
  List<CrossTradeResponse> get orderHistory => List.unmodifiable(_orderHistory);

  /// Send test order to NinjaTrader via CrossTrade webhook
  Future<CrossTradeResponse> sendTestOrder({
    String symbol = 'MNQ',
    String action = 'BUY',
    int quantity = 1,
    int stopLossTicks = 10,
    int takeProfitTicks = 20,
  }) async {
    print('\n=== SENDING ORDER TO CROSSTRADE WEBHOOK ===');
    print('Symbol: $symbol');
    print('Action: $action');
    print('Quantity: $quantity');
    print('Stop Loss: $stopLossTicks ticks');
    print('Take Profit: $takeProfitTicks ticks');
    
    // Build plain/text payload (semicolon-delimited)
    final orderPayload = _buildOrderPayload(
      symbol: symbol,
      action: action,
      quantity: quantity,
      stopLossTicks: stopLossTicks,
      takeProfitTicks: takeProfitTicks,
    );

    try {
      print('📤 Sending to CrossTrade...');
      print('   Platform: ${kIsWeb ? 'WEB (via relay)' : 'DESKTOP/MOBILE (direct)'}');
      print('   URL: $_targetUrl');
      print('   Payload:\n$orderPayload');
      
      final response = await http.post(
        Uri.parse(_targetUrl),
        headers: {
          'Content-Type': 'text/plain', // CrossTrade expects plain/text
        },
        body: orderPayload,
      ).timeout(const Duration(seconds: 10));

      print('📥 Response received from CrossTrade');
      print('   Status Code: ${response.statusCode}');
      print('   Body: ${response.body}');

      final result = CrossTradeResponse(
        success: response.statusCode == 200 || response.statusCode == 201,
        statusCode: response.statusCode,
        responseBody: response.body,
        orderPayload: {
          'symbol': symbol,
          'action': action,
          'quantity': quantity,
          'stopLossTicks': stopLossTicks,
          'takeProfitTicks': takeProfitTicks,
        },
        timestamp: DateTime.now(),
        errorMessage: null,
      );

      if (result.success) {
        print('✅ Order sent successfully to CrossTrade!');
        print('   Check NinjaTrader for position confirmation');
      } else {
        print('❌ Order failed with status: ${response.statusCode}');
        print('   Response: ${response.body}');
      }

      _orderHistory.add(result);
      _orderResponseController.add(result);
      
      return result;
    } catch (e) {
      print('❌ ERROR sending order to CrossTrade!');
      print('   Error: $e');
      print('   URL: $_targetUrl');
      print('');
      if (kIsWeb) {
        print('⚠️  WEB MODE - Please ensure:');
        print('   1. Relay server is running: node backend/server.js');
        print('   2. Relay server is on port 3000');
        print('   3. Internet connection is active');
        print('   4. NinjaTrader is running and connected');
      } else {
        print('⚠️  DESKTOP/MOBILE MODE - Please ensure:');
        print('   1. Internet connection is active');
        print('   2. CrossTrade webhook URL is correct');
        print('   3. NinjaTrader is running and connected');
        print('   4. Account name is correct: $_account');
      }
      
      final result = CrossTradeResponse(
        success: false,
        statusCode: 0,
        responseBody: '',
        orderPayload: {
          'symbol': symbol,
          'action': action,
          'quantity': quantity,
          'stopLossTicks': stopLossTicks,
          'takeProfitTicks': takeProfitTicks,
        },
        timestamp: DateTime.now(),
        errorMessage: e.toString(),
      );

      _orderHistory.add(result);
      _orderResponseController.add(result);
      
      return result;
    }
  }

  /// Send custom order with full parameters
  Future<CrossTradeResponse> sendOrder({
    required String symbol,
    required String action,
    required int quantity,
    String orderType = 'MARKET',
    int? stopLossTicks,
    int? takeProfitTicks,
    double? limitPrice,
  }) async {
    print('\n=== SENDING CUSTOM ORDER TO CROSSTRADE ===');
    
    final orderPayload = _buildOrderPayload(
      symbol: symbol,
      action: action,
      quantity: quantity,
      orderType: orderType,
      stopLossTicks: stopLossTicks,
      takeProfitTicks: takeProfitTicks,
      limitPrice: limitPrice,
    );

    try {
      print('📤 Sending to CrossTrade...');
      print('   Platform: ${kIsWeb ? 'WEB (via relay)' : 'DESKTOP/MOBILE (direct)'}');
      print('   Payload:\n$orderPayload');
      
      final response = await http.post(
        Uri.parse(_targetUrl),
        headers: {
          'Content-Type': 'text/plain',
        },
        body: orderPayload,
      ).timeout(const Duration(seconds: 10));

      print('📥 Response: ${response.statusCode}');
      print('   Body: ${response.body}');

      final result = CrossTradeResponse(
        success: response.statusCode == 200 || response.statusCode == 201,
        statusCode: response.statusCode,
        responseBody: response.body,
        orderPayload: {
          'symbol': symbol,
          'action': action,
          'quantity': quantity,
          'orderType': orderType,
          if (stopLossTicks != null) 'stopLossTicks': stopLossTicks,
          if (takeProfitTicks != null) 'takeProfitTicks': takeProfitTicks,
          if (limitPrice != null) 'limitPrice': limitPrice,
        },
        timestamp: DateTime.now(),
        errorMessage: null,
      );

      _orderHistory.add(result);
      _orderResponseController.add(result);
      
      return result;
    } catch (e) {
      print('❌ ERROR: $e');
      
      final result = CrossTradeResponse(
        success: false,
        statusCode: 0,
        responseBody: '',
        orderPayload: {
          'symbol': symbol,
          'action': action,
          'quantity': quantity,
        },
        timestamp: DateTime.now(),
        errorMessage: e.toString(),
      );

      _orderHistory.add(result);
      _orderResponseController.add(result);
      
      return result;
    }
  }

  /// Convert symbol to NinjaTrader format
  /// MNQ -> MNQ1! (front month continuous contract)
  /// MES -> MES1!
  /// ES -> ES1!
  String _convertToNinjaTraderSymbol(String symbol) {
    // Use continuous contract format: SYMBOL1!
    // The "1!" means front month (nearest expiration)
    return '${symbol}1!';
  }

  /// Build plain/text order payload (semicolon-delimited format)
  String _buildOrderPayload({
    required String symbol,
    required String action,
    required int quantity,
    String orderType = 'MARKET',
    int? stopLossTicks,
    int? takeProfitTicks,
    double? limitPrice,
  }) {
    final buffer = StringBuffer();
    
    // Add API key if configured
    if (_apiKey != null && _apiKey!.isNotEmpty) {
      buffer.writeln('key=$_apiKey;');
    }
    
    // Required fields
    buffer.writeln('command=PLACE;');
    buffer.writeln('account=$_account;');
    // Convert symbol to NinjaTrader format (e.g., MNQ -> MNQ 12-25)
    final ntSymbol = _convertToNinjaTraderSymbol(symbol);
    buffer.writeln('instrument=$ntSymbol;');
    buffer.writeln('action=$action;');
    buffer.writeln('qty=$quantity;');
    buffer.writeln('order_type=$orderType;');
    buffer.writeln('tif=DAY;');
    
    // Optional fields
    if (limitPrice != null) {
      buffer.writeln('limit_price=$limitPrice;');
    }
    
    // Stop loss and take profit (price offsets, not ticks)
    if (stopLossTicks != null) {
      // For futures, 1 tick = 0.25 for MNQ/MES
      // Stop loss is negative (below entry for long, above for short)
      final stopLossOffset = stopLossTicks * 0.25;
      buffer.writeln('stop_loss=-$stopLossOffset;');
    }
    
    if (takeProfitTicks != null) {
      // Take profit is positive (above entry for long, below for short)
      final takeProfitOffset = takeProfitTicks * 0.25;
      buffer.writeln('take_profit=$takeProfitOffset;');
    }
    
    return buffer.toString();
  }

  /// Test CrossTrade connection
  Future<bool> testConnection() async {
    print('\n🔌 Testing CrossTrade connection...');
    print('   Platform: ${kIsWeb ? 'WEB (via relay)' : 'DESKTOP/MOBILE (direct)'}');
    print('   URL: $_targetUrl');
    
    try {
      if (kIsWeb) {
        // For web, test the relay server
        final response = await http.get(
          Uri.parse('http://localhost:3000/health'),
        ).timeout(const Duration(seconds: 5));
        
        if (response.statusCode == 200) {
          print('✅ Relay server is running!');
          print('   Response: ${response.body}');
          return true;
        } else {
          print('⚠️ Relay server responded with: ${response.statusCode}');
          return false;
        }
      } else {
        // For desktop/mobile, just verify URL format
        final uri = Uri.parse(_webhookUrl);
        
        if (uri.scheme == 'https' && uri.host == 'app.crosstrade.io') {
          print('✅ CrossTrade webhook URL is valid!');
          print('   Ready to send orders');
          return true;
        } else {
          print('⚠️ Invalid webhook URL format');
          return false;
        }
      }
    } catch (e) {
      print('❌ Connection test failed!');
      print('   Error: $e');
      if (kIsWeb) {
        print('   Make sure relay server is running: node backend/server.js');
      }
      return false;
    }
  }

  void dispose() {
    _orderResponseController.close();
  }
}

/// CrossTrade order response
class CrossTradeResponse {
  final bool success;
  final int statusCode;
  final String responseBody;
  final Map<String, dynamic> orderPayload;
  final DateTime timestamp;
  final String? errorMessage;

  CrossTradeResponse({
    required this.success,
    required this.statusCode,
    required this.responseBody,
    required this.orderPayload,
    required this.timestamp,
    this.errorMessage,
  });

  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }

  String get symbol => orderPayload['symbol'] ?? 'N/A';
  String get action => orderPayload['action'] ?? 'N/A';
  int get quantity => orderPayload['quantity'] ?? 0;
}
