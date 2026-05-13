class SkillUsage {
  final int skillId;
  final String name;
  final String purpose;
  final String type;
  final String riskLevel;
  final bool enabled;
  final String tags;
  final String agentScope;
  final String updatedAt;

  const SkillUsage({
    required this.skillId,
    required this.name,
    required this.purpose,
    required this.type,
    required this.riskLevel,
    this.enabled = false,
    this.tags = '',
    this.agentScope = '',
    this.updatedAt = '',
  });

  factory SkillUsage.fromJson(Map<String, dynamic> json) => SkillUsage(
        skillId: json['skill_id'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        purpose: json['purpose'] as String? ?? '',
        type: json['type'] as String? ?? '',
        riskLevel: json['risk_level'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? false,
        tags: json['tags'] as String? ?? '',
        agentScope: json['agent_scope'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );
}
