import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'logging_service.dart';
import 'error_handler_service.dart';

/// Connection status
enum ConnectionStatus {
  connected,
  disconnected,
  reconnecting,
  error,
}

/// Connection manager with retry logic
class ConnectionManagerService {
  static final ConnectionManagerService _instance = ConnectionManagerService._internal();
  factory ConnectionManagerService() => _instance;
  ConnectionManagerService._internal();

  final LoggingService _logger = LoggingService();
  final ErrorHandlerService _errorHandler = ErrorHandlerService();
  final Connectivity _connectivity = Connectivity();

  final _statusController = StreamController<ConnectionStatus>.broadcast();
  Stream<ConnectionStatus> get statusStream => _statusController.stream;

  ConnectionStatus _currentStatus = ConnectionStatus.disconnected;
  ConnectionStatus get currentStatus => _currentStatus;

  StreamSubscription? _connectivitySubscription;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;

  static const int maxReconnectAttempts = 5;
  static const Duration initialRetryDelay = Duration(seconds: 2);
  static const Duration maxRetryDelay = Duration(seconds: 60);

  /// Initialize connection manager
  Future<void> initialize() async {
    _logger.info('Initializing connection manager');

    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );

    // Check initial connectivity
    final result = await _connectivity.checkConnectivity();
    _onConnectivityChanged(result);
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final hasConnection = results.any((result) => 
      result != ConnectivityResult.none
    );

    if (hasConnection) {
      _logger.info('Network connection detected');
      if (_currentStatus == ConnectionStatus.disconnected) {
        _attemptReconnect();
      }
    } else {
      _logger.warning('Network connection lost');
      _updateStatus(ConnectionStatus.disconnected);
      _cancelReconnect();
    }
  }

  /// Attempt to reconnect
  void _attemptReconnect() {
    if (_reconnectAttempts >= maxReconnectAttempts) {
      _logger.error('Max reconnection attempts reached');
      _errorHandler.handleError(
        'Failed to reconnect after $maxReconnectAttempts attempts',
        type: ErrorType.network,
        severity: ErrorSeverity.error,
      );
      _updateStatus(ConnectionStatus.error);
      return;
    }

    _reconnectAttempts++;
    _updateStatus(ConnectionStatus.reconnecting);

    final delay = _calculateRetryDelay(_reconnectAttempts);
    _logger.info(
      'Reconnection attempt $_reconnectAttempts/$maxReconnectAttempts in ${delay.inSeconds}s',
    );

    _reconnectTimer = Timer(delay, () async {
      try {
        // Test connection (implement your actual connection test)
        final connected = await _testConnection();

        if (connected) {
          _logger.info('Reconnection successful');
          _reconnectAttempts = 0;
          _updateStatus(ConnectionStatus.connected);
        } else {
          _logger.warning('Reconnection failed, retrying...');
          _attemptReconnect();
        }
      } catch (e, stackTrace) {
        _logger.error('Reconnection error: $e');
        _errorHandler.handleError(
          e,
          stackTrace: stackTrace,
          type: ErrorType.network,
        );
        _attemptReconnect();
      }
    });
  }

  /// Calculate exponential backoff delay
  Duration _calculateRetryDelay(int attempt) {
    final delay = initialRetryDelay * (1 << (attempt - 1));
    return delay > maxRetryDelay ? maxRetryDelay : delay;
  }

  /// Test connection (implement based on your backend)
  Future<bool> _testConnection() async {
    // Implement actual connection test
    // For now, just check network connectivity
    final result = await _connectivity.checkConnectivity();
    return result.any((r) => r != ConnectivityResult.none);
  }

  /// Update connection status
  void _updateStatus(ConnectionStatus status) {
    if (_currentStatus != status) {
      _currentStatus = status;
      _statusController.add(status);
      _logger.info('Connection status: ${status.name}');
    }
  }

  /// Cancel reconnection attempts
  void _cancelReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
  }

  /// Force reconnect
  void forceReconnect() {
    _logger.info('Force reconnect requested');
    _cancelReconnect();
    _reconnectAttempts = 0;
    _attemptReconnect();
  }

  /// Reset connection manager
  void reset() {
    _cancelReconnect();
    _reconnectAttempts = 0;
    _updateStatus(ConnectionStatus.disconnected);
    _logger.info('Connection manager reset');
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _cancelReconnect();
    _statusController.close();
  }
}
