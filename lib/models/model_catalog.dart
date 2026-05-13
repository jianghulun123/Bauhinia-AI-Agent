class ModelCatalog {
  final int id;
  final int channelId;
  final String providerModelId;
  final String displayName;
  final bool enabled;
  final String capabilities;
  final String limits;
  final String defaultParams;
  final String source;
  final String lastTestStatus;
  final String lastTestMessage;
  final String createdAt;
  final String updatedAt;

  const ModelCatalog({
    required this.id,
    required this.channelId,
    required this.providerModelId,
    this.displayName = '',
    this.enabled = true,
    this.capabilities = '',
    this.limits = '',
    this.defaultParams = '',
    this.source = '',
    this.lastTestStatus = '',
    this.lastTestMessage = '',
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory ModelCatalog.fromJson(Map<String, dynamic> json) => ModelCatalog(
        id: json['id'] as int? ?? 0,
        channelId: json['channel_id'] as int? ?? 0,
        providerModelId: json['provider_model_id'] as String? ?? '',
        displayName: json['display_name'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? true,
        capabilities: json['capabilities'] as String? ?? '',
        limits: json['limits'] as String? ?? '',
        defaultParams: json['default_params'] as String? ?? '',
        source: json['source'] as String? ?? '',
        lastTestStatus: json['last_test_status'] as String? ?? '',
        lastTestMessage: json['last_test_message'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'channel_id': channelId,
        'provider_model_id': providerModelId,
        'display_name': displayName,
        'enabled': enabled,
        'capabilities': capabilities,
        'limits': limits,
        'default_params': defaultParams,
      };
}
