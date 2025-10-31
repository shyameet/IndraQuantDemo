import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Log levels
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

/// Log entry
class LogEntry {
  final LogLevel level;
  final String message;
  final DateTime timestamp;
  final String? error;
  final Map<String, dynamic>? context;

  LogEntry({
    required this.level,
    required this.message,
    DateTime? timestamp,
    this.error,
    this.context,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'level': level.name,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'error': error,
      'context': context,
    };
  }

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      level: LogLevel.values.firstWhere((l) => l.name == json['level']),
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      error: json['error'] as String?,
      context: json['context'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() {
    final levelStr = level.name.toUpperCase().padRight(8);
    final timeStr = '${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}:'
        '${timestamp.second.toString().padLeft(2, '0')}';
    return '[$timeStr] $levelStr $message';
  }
}

/// Comprehensive logging service
class LoggingService {
  static final LoggingService _instance = LoggingService._internal();
  factory LoggingService() => _instance;
  LoggingService._internal();

  final List<LogEntry> _logs = [];
  final _logController = StreamController<LogEntry>.broadcast();
  Stream<LogEntry> get logStream => _logController.stream;

  static const int maxLogsInMemory = 1000;
  static const String storageKey = 'app_logs';

  /// Initialize logging service
  Future<void> initialize() async {
    await _loadLogs();
    info('Logging service initialized');
  }

  /// Log debug message
  void debug(String message, {Map<String, dynamic>? context}) {
    _log(LogLevel.debug, message, context: context);
  }

  /// Log info message
  void info(String message, {Map<String, dynamic>? context}) {
    _log(LogLevel.info, message, context: context);
  }

  /// Log warning
  void warning(String message, {Map<String, dynamic>? context}) {
    _log(LogLevel.warning, message, context: context);
  }

  /// Log error
  void error(String message, {String? error, Map<String, dynamic>? context}) {
    _log(LogLevel.error, message, error: error, context: context);
  }

  /// Log critical error
  void critical(String message, {String? error, Map<String, dynamic>? context}) {
    _log(LogLevel.critical, message, error: error, context: context);
  }

  /// Internal log method
  void _log(
    LogLevel level,
    String message, {
    String? error,
    Map<String, dynamic>? context,
  }) {
    final entry = LogEntry(
      level: level,
      message: message,
      error: error,
      context: context,
    );

    _logs.add(entry);
    _logController.add(entry);

    // Print to console in debug mode
    if (kDebugMode) {
      debugPrint(entry.toString());
      if (error != null) {
        debugPrint('  Error: $error');
      }
      if (context != null) {
        debugPrint('  Context: $context');
      }
    }

    // Trim logs if too many
    if (_logs.length > maxLogsInMemory) {
      _logs.removeRange(0, _logs.length - maxLogsInMemory);
    }

    // Persist critical logs immediately
    if (level == LogLevel.critical || level == LogLevel.error) {
      _saveLogs();
    }
  }

  /// Get logs by level
  List<LogEntry> getLogsByLevel(LogLevel level) {
    return _logs.where((log) => log.level == level).toList();
  }

  /// Get recent logs
  List<LogEntry> getRecentLogs({int count = 100}) {
    final startIndex = _logs.length > count ? _logs.length - count : 0;
    return _logs.sublist(startIndex);
  }

  /// Get logs for today
  List<LogEntry> getTodayLogs() {
    final today = DateTime.now();
    return _logs.where((log) {
      return log.timestamp.year == today.year &&
          log.timestamp.month == today.month &&
          log.timestamp.day == today.day;
    }).toList();
  }

  /// Export logs as JSON
  String exportLogs() {
    final data = {
      'exportDate': DateTime.now().toIso8601String(),
      'totalLogs': _logs.length,
      'logs': _logs.map((log) => log.toJson()).toList(),
    };
    return jsonEncode(data);
  }

  /// Export logs as CSV
  String exportLogsAsCsv() {
    final buffer = StringBuffer();
    buffer.writeln('Timestamp,Level,Message,Error,Context');

    for (final log in _logs) {
      final timestamp = log.timestamp.toIso8601String();
      final level = log.level.name;
      final message = _escapeCsv(log.message);
      final error = _escapeCsv(log.error ?? '');
      final context = _escapeCsv(jsonEncode(log.context ?? {}));

      buffer.writeln('$timestamp,$level,$message,$error,$context');
    }

    return buffer.toString();
  }

  String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Clear all logs
  void clearLogs() {
    _logs.clear();
    _saveLogs();
    info('Logs cleared');
  }

  /// Save logs to persistent storage
  Future<void> _saveLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recentLogs = getRecentLogs(count: 500); // Save last 500 logs
      final json = recentLogs.map((log) => log.toJson()).toList();
      await prefs.setString(storageKey, jsonEncode(json));
    } catch (e) {
      debugPrint('Error saving logs: $e');
    }
  }

  /// Load logs from persistent storage
  Future<void> _loadLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(storageKey);
      if (jsonStr != null) {
        final List<dynamic> json = jsonDecode(jsonStr);
        _logs.clear();
        _logs.addAll(json.map((j) => LogEntry.fromJson(j)));
      }
    } catch (e) {
      debugPrint('Error loading logs: $e');
    }
  }

  void dispose() {
    _saveLogs();
    _logController.close();
  }
}
