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
