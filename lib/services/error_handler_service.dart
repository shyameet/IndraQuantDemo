import 'dart:async';
import 'package:flutter/foundation.dart';
import 'logging_service.dart';

/// Error types for categorization
enum ErrorType {
  network,
  broker,
  authentication,
  validation,
  riskManagement,
  orderExecution,
  dataProcessing,
  unknown,
}

/// Error severity levels
enum ErrorSeverity {
  info,
  warning,
  error,
  critical,
}

/// Application error with context
class AppError {
  final ErrorType type;
  final ErrorSeverity severity;
  final String message;
  final String? details;
  final StackTrace? stackTrace;
  final DateTime timestamp;
  final Map<String, dynamic>? context;

  AppError({
    required this.type,
    required this.severity,
    required this.message,
    this.details,
    this.stackTrace,
    DateTime? timestamp,
    this.context,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'severity': severity.name,
      'message': message,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
      'context': context,
      'stackTrace': stackTrace?.toString(),
    };
  }
}

/// Global error handler service
class ErrorHandlerService {
  static final ErrorHandlerService _instance = ErrorHandlerService._internal();
  factory ErrorHandlerService() => _instance;
  ErrorHandlerService._internal();

  final LoggingService _logger = LoggingService();
  final _errorController = StreamController<AppError>.broadcast();
  Stream<AppError> get errorStream => _errorController.stream;

  final List<AppError> _errorHistory = [];
  List<AppError> get errorHistory => List.unmodifiable(_errorHistory);

  /// Handle error with automatic categorization
  void handleError(
    dynamic error, {
    StackTrace? stackTrace,
    ErrorType? type,
    ErrorSeverity? severity,
    Map<String, dynamic>? context,
  }) {
    final appError = _categorizeError(
      error,
      stackTrace: stackTrace,
      type: type,
      severity: severity,
      context: context,
    );

    _logError(appError);
    _errorHistory.add(appError);
    _errorController.add(appError);

    // Keep only last 100 errors
    if (_errorHistory.length > 100) {
      _errorHistory.removeAt(0);
    }
  }

  /// Categorize error automatically
  AppError _categorizeError(
    dynamic error, {
    StackTrace? stackTrace,
    ErrorType? type,
    ErrorSeverity? severity,
    Map<String, dynamic>? context,
  }) {
    String message = error.toString();
    ErrorType errorType = type ?? ErrorType.unknown;
    ErrorSeverity errorSeverity = severity ?? ErrorSeverity.error;

    // Auto-categorize based on error message
    if (type == null) {
      if (message.contains('SocketException') ||
          message.contains('TimeoutException') ||
          message.contains('Connection')) {
        errorType = ErrorType.network;
      } else if (message.contains('Authentication') ||
          message.contains('Unauthorized')) {
        errorType = ErrorType.authentication;
        errorSeverity = ErrorSeverity.critical;
      } else if (message.contains('Order') || message.contains('Trade')) {
        errorType = ErrorType.orderExecution;
        errorSeverity = ErrorSeverity.critical;
      } else if (message.contains('Risk') || message.contains('Limit')) {
        errorType = ErrorType.riskManagement;
        errorSeverity = ErrorSeverity.warning;
      }
    }

    return AppError(
      type: errorType,
      severity: errorSeverity,
      message: message,
      details: error is Exception ? error.toString() : null,
      stackTrace: stackTrace,
      context: context,
    );
  }

  /// Log error based on severity
  void _logError(AppError error) {
    final logMessage = '${error.type.name.toUpperCase()}: ${error.message}';

    switch (error.severity) {
      case ErrorSeverity.info:
        _logger.info(logMessage, context: error.context);
        break;
      case ErrorSeverity.warning:
        _logger.warning(logMessage, context: error.context);
        break;
      case ErrorSeverity.error:
        _logger.error(logMessage, error: error.message, context: error.context);
        break;
      case ErrorSeverity.critical:
        _logger.critical(logMessage, error: error.message, context: error.context);
        if (kDebugMode) {
          debugPrint('🚨 CRITICAL ERROR: ${error.message}');
          if (error.stackTrace != null) {
            debugPrint(error.stackTrace.toString());
          }
        }
        break;
    }
  }

  /// Get errors by type
  List<AppError> getErrorsByType(ErrorType type) {
    return _errorHistory.where((e) => e.type == type).toList();
  }

  /// Get errors by severity
  List<AppError> getErrorsBySeverity(ErrorSeverity severity) {
    return _errorHistory.where((e) => e.severity == severity).toList();
  }

  /// Get critical errors
  List<AppError> getCriticalErrors() {
    return getErrorsBySeverity(ErrorSeverity.critical);
  }

  /// Clear error history
  void clearHistory() {
    _errorHistory.clear();
    _logger.info('Error history cleared');
  }

  /// Export errors as JSON
  String exportErrors() {
    return _logger.exportLogs();
  }

  void dispose() {
    _errorController.close();
  }
}

/// Extension for easy error handling
extension ErrorHandling on Future {
  Future<T> handleError<T>({
    ErrorType? type,
    ErrorSeverity? severity,
    Map<String, dynamic>? context,
  }) {
    return this.catchError((error, stackTrace) {
      ErrorHandlerService().handleError(
        error,
        stackTrace: stackTrace,
        type: type,
        severity: severity,
        context: context,
      );
      throw error;
    });
  }
}
