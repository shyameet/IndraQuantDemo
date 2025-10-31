import 'package:flutter/foundation.dart';

/// Application configuration and environment management
class AppConfig {
  // Environment
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
  static bool get isStaging => environment == 'staging';

  // API Configuration (DO NOT commit real keys)
  static const String crossTradeApiKey = String.fromEnvironment(
    'CROSSTRADE_API_KEY',
    defaultValue: '', // Empty in development, set via environment
  );

  static const String crossTradeWebhookUrl = String.fromEnvironment(
    'CROSSTRADE_WEBHOOK_URL',
    defaultValue: 'http://localhost:3000/webhook',
  );

  // Feature Flags
  static const bool enableRealTrading = bool.fromEnvironment(
    'ENABLE_REAL_TRADING',
    defaultValue: false,
  );

  static const bool enableDemoMode = bool.fromEnvironment(
    'ENABLE_DEMO_MODE',
    defaultValue: true,
  );

  // Trading Limits (Production Safety)
  static const int maxDailyTrades = int.fromEnvironment(
    'MAX_DAILY_TRADES',
    defaultValue: 10,
  );

  static const double maxPositionSize = double.fromEnvironment(
    'MAX_POSITION_SIZE',
    defaultValue: 5.0,
  );

  static const double maxDailyLoss = double.fromEnvironment(
    'MAX_DAILY_LOSS',
    defaultValue: 500.0,
  );

  // Logging
  static const bool enableDetailedLogging = bool.fromEnvironment(
    'ENABLE_DETAILED_LOGGING',
    defaultValue: true,
  );

  static const bool enableErrorReporting = bool.fromEnvironment(
    'ENABLE_ERROR_REPORTING',
    defaultValue: false,
  );

  // Network Configuration
  static const int networkTimeoutSeconds = int.fromEnvironment(
    'NETWORK_TIMEOUT_SECONDS',
    defaultValue: 30,
  );

  static const int maxRetryAttempts = int.fromEnvironment(
    'MAX_RETRY_ATTEMPTS',
    defaultValue: 3,
  );

  // Validate configuration
  static bool validateConfig() {
    if (isProduction) {
      if (crossTradeApiKey.isEmpty) {
        debugPrint('❌ PRODUCTION ERROR: CrossTrade API key not set');
        return false;
      }
      if (enableRealTrading && enableDemoMode) {
        debugPrint('⚠️ WARNING: Both real trading and demo mode enabled');
      }
    }
    return true;
  }

  // Get configuration summary
  static Map<String, dynamic> getConfigSummary() {
    return {
      'environment': environment,
      'realTradingEnabled': enableRealTrading,
      'demoModeEnabled': enableDemoMode,
      'maxDailyTrades': maxDailyTrades,
      'maxPositionSize': maxPositionSize,
      'maxDailyLoss': maxDailyLoss,
      'detailedLogging': enableDetailedLogging,
      'errorReporting': enableErrorReporting,
    };
  }
}
