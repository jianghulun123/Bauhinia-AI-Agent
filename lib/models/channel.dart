class ModelChannel {
  final int id;
  final String name;
  final String type;
  final String baseUrl;
  final String apiKeyRef;
  final String apiKey;
  final bool enabled;
  final int priority;
  final int timeoutSeconds;
  final int maxRetries;
  final String headers;
  final String extraBody;
  final String disabledParams;
  final String lastTestStatus;
  final String lastTestMessage;
  final String createdAt;
  final String updatedAt;

  const ModelChannel({
    required this.id,
    required this.name,
    required this.type,
    this.baseUrl = '',
    this.apiKeyRef = '',
    this.apiKey = '',
    this.enabled = true,
    this.priority = 0,
    this.timeoutSeconds = 60,
    this.maxRetries = 2,
    this.headers = '',
    this.extraBody = '',
    this.disabledParams = '',
    this.lastTestStatus = '',
    this.lastTestMessage = '',
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory ModelChannel.fromJson(Map<String, dynamic> json) => ModelChannel(
        id: json['id'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        type: json['type'] as String? ?? '',
        baseUrl: json['base_url'] as String? ?? '',
        apiKeyRef: json['api_key_ref'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? true,
        priority: json['priority'] as int? ?? 0,
        timeoutSeconds: json['timeout_seconds'] as int? ?? 60,
        maxRetries: json['max_retries'] as int? ?? 2,
        headers: json['headers'] as String? ?? '',
        extraBody: json['extra_body'] as String? ?? '',
        disabledParams: json['disabled_params'] as String? ?? '',
        lastTestStatus: json['last_test_status'] as String? ?? '',
        lastTestMessage: json['last_test_message'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        if (id > 0) 'id': id,
        'name': name,
        'type': type,
        'base_url': baseUrl,
        'api_key': apiKey,
        'enabled': enabled,
        'priority': priority,
        'timeout_seconds': timeoutSeconds,
        'max_retries': maxRetries,
        'headers': headers,
        'extra_body': extraBody,
        'disabled_params': disabledParams,
      };
}
