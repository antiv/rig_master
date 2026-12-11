class RigSetlist {
  const RigSetlist({
    required this.id,
    required this.name,
    this.notes = '',
    required this.presetIds,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String notes;
  final List<String> presetIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  RigSetlist copyWith({
    String? id,
    String? name,
    String? notes,
    List<String>? presetIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RigSetlist(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      presetIds: presetIds ?? this.presetIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'notes': notes,
        'presetIds': presetIds,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory RigSetlist.fromJson(Map<String, dynamic> json) {
    final created =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now();
    final updated =
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? created;
    final rawIds = json['presetIds'] as List<dynamic>? ?? const [];
    return RigSetlist(
      id: (json['id'] as String? ?? '').trim(),
      name: (json['name'] as String? ?? '').trim(),
      notes: (json['notes'] as String? ?? '').trim(),
      presetIds: rawIds
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      createdAt: created,
      updatedAt: updated,
    );
  }
}
