class Workflow {
  final int id;
  final String name;
  final String description;
  final String triggerRule;
  final String steps;
  final String requiredConfirmations;
  final bool enabled;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  const Workflow({
    required this.id,
    required this.name,
    this.description = '',
    this.triggerRule = '',
    this.steps = '',
    this.requiredConfirmations = '',
    this.enabled = true,
    this.createdBy = '',
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory Workflow.fromJson(Map<String, dynamic> json) => Workflow(
        id: json['id'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        triggerRule: json['trigger_rule'] as String? ?? '',
        steps: json['steps'] as String? ?? '',
        requiredConfirmations: json['required_confirmations'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? true,
        createdBy: json['created_by'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'trigger_rule': triggerRule,
        'steps': steps,
        'required_confirmations': requiredConfirmations,
        'enabled': enabled,
      };
}
