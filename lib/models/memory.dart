class MemoryEntry {
  final int id;
  final int agentId;
  final String level;
  final String title;
  final String filePath;
  final String summary;
  final String type;
  final String tags;
  final int importance;
  final String status;
  final String source;
  final String createdAt;
  final String updatedAt;

  const MemoryEntry({
    required this.id,
    required this.agentId,
    required this.level,
    required this.title,
    this.filePath = '',
    this.summary = '',
    this.type = '',
    this.tags = '',
    this.importance = 0,
    this.status = '',
    this.source = '',
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory MemoryEntry.fromJson(Map<String, dynamic> json) => MemoryEntry(
        id: json['id'] as int? ?? 0,
        agentId: json['agent_id'] as int? ?? 0,
        level: json['level'] as String? ?? '',
        title: json['title'] as String? ?? '',
        filePath: json['file_path'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        type: json['type'] as String? ?? '',
        tags: json['tags'] as String? ?? '',
        importance: json['importance'] as int? ?? 0,
        status: json['status'] as String? ?? '',
        source: json['source'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'agent_id': agentId,
        'title': title,
        'level': level,
        'type': type,
        'importance': importance,
        'tags': tags,
        'source': source,
      };
}
