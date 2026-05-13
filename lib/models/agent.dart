class Agent {
  final int id;
  final String name;
  final String description;
  final String role;
  final String systemPrompt;
  final String modelConfig;
  final String memoryPolicy;
  final String skillPolicy;
  final String workflowPolicy;
  final bool enabled;
  final String createdAt;
  final String updatedAt;

  const Agent({
    required this.id,
    required this.name,
    this.description = '',
    this.role = '',
    this.systemPrompt = '',
    this.modelConfig = '',
    this.memoryPolicy = '',
    this.skillPolicy = '',
    this.workflowPolicy = '',
    this.enabled = true,
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory Agent.fromJson(Map<String, dynamic> json) => Agent(
        id: json['id'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        role: json['role'] as String? ?? '',
        systemPrompt: json['system_prompt'] as String? ?? '',
        modelConfig: json['model_config'] as String? ?? '',
        memoryPolicy: json['memory_policy'] as String? ?? '',
        skillPolicy: json['skill_policy'] as String? ?? '',
        workflowPolicy: json['workflow_policy'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? true,
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        if (id > 0) 'id': id,
        'name': name,
        'description': description,
        'role': role,
        'system_prompt': systemPrompt,
        'model_config': modelConfig,
        'memory_policy': memoryPolicy,
        'skill_policy': skillPolicy,
        'workflow_policy': workflowPolicy,
        'enabled': enabled,
      };
}
