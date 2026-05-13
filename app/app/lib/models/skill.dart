class Skill {
  final int id;
  final String name;
  final String description;
  final String type;
  final int currentVersion;
  final String parametersSchema;
  final String executionSteps;
  final String permissionScope;
  final String riskLevel;
  final String confirmPolicy;
  final bool enabled;
  final String status;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  const Skill({
    required this.id,
    required this.name,
    this.description = '',
    required this.type,
    this.currentVersion = 1,
    this.parametersSchema = '',
    this.executionSteps = '',
    this.permissionScope = '',
    this.riskLevel = 'low',
    this.confirmPolicy = 'once',
    this.enabled = false,
    this.status = '',
    this.createdBy = '',
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory Skill.fromJson(Map<String, dynamic> json) => Skill(
        id: json['id'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        type: json['type'] as String? ?? '',
        currentVersion: json['current_version'] as int? ?? 1,
        parametersSchema: json['parameters_schema'] as String? ?? '',
        executionSteps: json['execution_steps'] as String? ?? '',
        permissionScope: json['permission_scope'] as String? ?? '',
        riskLevel: json['risk_level'] as String? ?? 'low',
        confirmPolicy: json['confirm_policy'] as String? ?? 'once',
        enabled: json['enabled'] as bool? ?? false,
        status: json['status'] as String? ?? '',
        createdBy: json['created_by'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'type': type,
        'parameters_schema': parametersSchema,
        'execution_steps': executionSteps,
        'permission_scope': permissionScope,
        'risk_level': riskLevel,
        'confirm_policy': confirmPolicy,
      };
}
