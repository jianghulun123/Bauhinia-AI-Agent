import 'api_client.dart';

class ShizukuStatus {
  final bool available;
  final String uid;
  final String mode;
  final bool authorized;
  final String version;
  final String message;
  final Map<String, dynamic> raw;

  const ShizukuStatus({
    this.available = false,
    this.authorized = false,
    this.uid = '',
    this.mode = '',
    this.version = '',
    this.message = '',
    this.raw = const {},
  });

  factory ShizukuStatus.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return ShizukuStatus(
      available: data['available'] as bool? ?? false,
      authorized: data['authorized'] as bool? ?? false,
      uid: data['uid']?.toString() ?? '',
      mode: data['mode'] as String? ?? '',
      version: data['version']?.toString() ?? '',
      message: data['message'] as String? ?? '',
      raw: json,
    );
  }
}

class ShizukuApi {
  final ApiClient _client;

  ShizukuApi(this._client);

  Future<ShizukuStatus> getStatus() async {
    final resp = await _client.get('/api/shizuku/status');
    return ShizukuStatus.fromJson(resp as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> execute(
    String capability, {
    Map<String, dynamic>? params,
    bool confirmed = false,
  }) async {
    final resp = await _client.post(
      '/api/shizuku/execute',
      body: {
        'capability': capability,
        'params': params ?? {},
        'confirmed': confirmed,
      },
    );
    return resp as Map<String, dynamic>;
  }

  Future<void> reportResult({
    required int executionLogId,
    required bool success,
    required String capability,
    required Object output,
    String error = '',
  }) async {
    await _client.post(
      '/api/shizuku/results',
      body: {
        'execution_log_id': executionLogId,
        'success': success,
        'capability': capability,
        'output': output,
        'error': error,
      },
    );
  }
}
