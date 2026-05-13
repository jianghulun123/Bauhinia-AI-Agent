import 'dart:convert';

class LogEntry {
  final DateTime timestamp;
  final String level;
  final String category;
  final String message;
  final Map<String, dynamic>? detail;

  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.category,
    required this.message,
    this.detail,
  });

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'level': level,
        'category': category,
        'message': message,
        if (detail != null) 'detail': detail,
      };
}

class LogService {
  final List<LogEntry> _logs = [];

  List<LogEntry> get logs => List.unmodifiable(_logs);

  void info(String category, String message, {Map<String, dynamic>? detail}) {
    _logs.add(LogEntry(
      timestamp: DateTime.now(),
      level: 'INFO',
      category: category,
      message: message,
      detail: detail,
    ));
  }

  void warn(String category, String message, {Map<String, dynamic>? detail}) {
    _logs.add(LogEntry(
      timestamp: DateTime.now(),
      level: 'WARN',
      category: category,
      message: message,
      detail: detail,
    ));
  }

  void error(String category, String message, {Map<String, dynamic>? detail}) {
    _logs.add(LogEntry(
      timestamp: DateTime.now(),
      level: 'ERROR',
      category: category,
      message: message,
      detail: detail,
    ));
  }

  void debug(String category, String message, {Map<String, dynamic>? detail}) {
    _logs.add(LogEntry(
      timestamp: DateTime.now(),
      level: 'DEBUG',
      category: category,
      message: message,
      detail: detail,
    ));
  }

  String exportText() {
    final buf = StringBuffer();
    for (final entry in _logs) {
      buf.writeln(
          '[${_fmt(entry.timestamp)}] [${entry.level}] [${entry.category}] ${entry.message}');
      if (entry.detail != null && entry.detail!.isNotEmpty) {
        buf.writeln('  └─ ${const JsonEncoder.withIndent('     ').convert(entry.detail)}');
      }
    }
    return buf.toString();
  }

  String exportJson() {
    return const JsonEncoder.withIndent('  ')
        .convert({'logs': _logs.map((e) => e.toJson()).toList()});
  }

  void clear() => _logs.clear();

  String _fmt(DateTime dt) {
    return '${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }
}
